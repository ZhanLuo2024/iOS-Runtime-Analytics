//
//  DggAnalyticsSDK.m
//  DggStatisticsSDK
//
//  Created by 罗展 on 2021/10/12.
//

#import "DggAnalyticsSDK.h"
#import "DggAnalyticsSDK+coreTelephony.h"
#import "DggAnalyticsSDK+NavigationStack.h"
#import "DggAnalyticsKeychainItem.h"
#import "DggAnalyticsDataBase.h"
#import "DggAnalyticsNetWork.h"
#import "DggAnalyticsExceptionHandler.h"
#include <sys/sysctl.h>


static NSString * const AnalyticsVersion = @"1.0.0";
static NSString * const DggAnalyticsKeychainService = @"cn.dggdata.dggAnalytics.id";
static NSString * const DggAnalyticsAnonymousId = @"cn.dggdata.anonymous_id";
static NSString * const DggAnalyticsLoginId = @"cn.Dggdata.login_id";
static NSInteger const DggAnalyticsDefalutFlushEventCount = 50;

@interface DggAnalyticsSDK ()

@property (nonatomic, strong) NSMutableDictionary <NSString *, id> *automaticProperties;

/// notification received flag
@property (nonatomic, assign) BOOL applicationWillResignActive;

/// loginId
@property (nonatomic, copy) NSString *loginId;

/// trackTimer
@property (nonatomic, strong) NSMutableDictionary <NSString *, NSDictionary *> *trackTimer;

/// database
@property (nonatomic, strong) DggAnalyticsDataBase *database;

/// network
@property (nonatomic, strong) DggAnalyticsNetWork *network;

/// serialQueue
@property (nonatomic, strong) dispatch_queue_t serialQueue;

/// upload timer
@property (nonatomic, strong) NSTimer *flushTimer;

/// save all event It`s not stop when app into background
@property (nonatomic, strong) NSMutableArray<NSString *> *enterBackgroundTrackTimerEvents;

@end

@implementation DggAnalyticsSDK {
    NSString *_anonymousId;
}

+ (instancetype)sharedInstance {
    return sharedInstance;
}

static DggAnalyticsSDK *sharedInstance = nil;
+ (void)startWithServerURL:(NSString *)urlString {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[DggAnalyticsSDK alloc] initWithServerURL:urlString];
    });
}

- (instancetype)initWithServerURL:(NSString *)url {
    self = [super init];
    if (self) {
        _enterBackgroundTrackTimerEvents = [NSMutableArray array];
        //
        _loginId = [[NSUserDefaults standardUserDefaults] objectForKey:DggAnalyticsLoginId];
        /// initialize track timer
        self.trackTimer = [NSMutableDictionary dictionary];
        /// initialize database
        _database = [[DggAnalyticsDataBase alloc] init];
        if (url.length > 0) {
            /// initialize network
            _network = [[DggAnalyticsNetWork alloc] initWithServerURL:[NSURL URLWithString:url]];
        }
        /// initialize serialQueue
        NSString *queueLabel = [NSString stringWithFormat:@"cn.Dggdata.%@.%p", self.class, self];
        _serialQueue = dispatch_queue_create([queueLabel UTF8String], DISPATCH_QUEUE_SERIAL);
        /// set local cache number
        _flushBulkSize = 100;
        /// start timer
        [self startFlushTimer];
        /// initialize exceptionHandler
        [DggAnalyticsExceptionHandler sharedInstance];
        /// setup listener
        [self setupListeners];
    }
    return self;
}

#pragma mark - ApplicationLifecycle
- (void)setupListeners {
    NSNotificationCenter *center = [NSNotificationCenter defaultCenter];
    
    //listen UIApplicationDidEnterBackgroundNotification
    [center addObserver:self selector:@selector(applicationDidEnterBackground:) name:UIApplicationDidEnterBackgroundNotification object:nil];
    
    //listen UIApplicationDidBecomeActiveNotification
    [center addObserver:self selector:@selector(applicationDidBecomeActive:) name:UIApplicationDidBecomeActiveNotification object:nil];
    
    //listen UIApplicationWillResignActiveNotification
    [center addObserver:self selector:@selector(applicationWillResignActive:) name:UIApplicationWillResignActiveNotification object:nil];
}

#pragma mark - notification methods
- (void)applicationDidEnterBackground:(NSNotification *)notification {
    NSLog(@"Application did enter background");
    
    self.applicationWillResignActive = NO;
    
    //event trigger
    [self track:@"$AppEnd" properties:nil];
    
    UIApplication *application = UIApplication.sharedApplication;
    // flag
    __block UIBackgroundTaskIdentifier backgroundTaskIdentifier = UIBackgroundTaskInvalid;
    // back ground task
    void (^endBackgroundTask)(void) = ^() {
        [application endBackgroundTask:backgroundTaskIdentifier];
        backgroundTaskIdentifier = UIBackgroundTaskInvalid;
    };
    // mark task
    backgroundTaskIdentifier = [application beginBackgroundTaskWithExpirationHandler:^{
        endBackgroundTask();
    }];

    dispatch_async(self.serialQueue, ^{
        // upload
        [self flushByEventCount:DggAnalyticsDefalutFlushEventCount background:YES];
        // stop back ground task
        endBackgroundTask();
    });
    
    //Suspend all events
    [self stopFlushTimer];
//    [self.trackTimer enumerateKeysAndObjectsUsingBlock:^(NSString * _Nonnull key, NSDictionary * _Nonnull obj, BOOL * _Nonnull stop) {
//        if (![obj[]]) {
//            <#statements#>
//        }
//    }];
}

- (void)applicationDidBecomeActive:(NSNotification *)notification {
    NSLog(@"Application did become active");
    
    if (self.applicationWillResignActive) {
        self.applicationWillResignActive = NO;
        
        return;
    }
    
    //event trigger
    [self track:@"$AppStart" properties:nil];
    
    //start timer
    [self startFlushTimer];
}

- (void)applicationWillResignActive:(NSNotification *)notification {
    NSLog(@"Application will resign active");
    
    self.applicationWillResignActive = YES;
}

#pragma mark - Login
- (void)login:(NSString *)loginId {
    if (loginId.length > 0) {
        self.loginId = loginId;
        
        [[NSUserDefaults standardUserDefaults] setObject:loginId forKey:DggAnalyticsLoginId];
        [[NSUserDefaults standardUserDefaults] synchronize];
    } else {
        self.loginId = nil;
        [[NSUserDefaults standardUserDefaults] removeObjectForKey:DggAnalyticsLoginId];
    }
}

#pragma mark - flush
- (void)flush {
    dispatch_async(self.serialQueue, ^{
        //50 event per one times
        [self flushByEventCount:DggAnalyticsDefalutFlushEventCount background:NO];
    });
    
}

#pragma mark - Properties
- (NSMutableDictionary <NSString *, id> *)collectAutomaticProperties {
    NSMutableDictionary *properties = [NSMutableDictionary dictionary];
    //appName
    properties[@"app_code_sp"] = self.appName;
    //System Type
    properties[@"os_sp"] = @"iOS";
    //Equipment manufacturer
    properties[@"brand_sp"] = @"Apple";
    //terminal type
    properties[@"terminal_code_sp"] = @"APP";
    //SDK version
    properties[@"lib_version_sp"] = AnalyticsVersion;
    //type of device
    properties[@"model_sp"] = [self deviceModel];
    //first app install
    if (![[NSUserDefaults standardUserDefaults] boolForKey:@"firstLaunch"]) {
        properties[@"$AppInstall"] = @(YES);
        [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"firstLaunch"];
    } else {
        [properties removeObjectForKey:@"$AppInstall"];
    }
    
    //get operator Infomation
    properties[@"carrier_sp"] = [self getOperatorInfomation];
    
    properties[@"device_id_sp"] = self.anonymousId;
    
    return [properties mutableCopy];
}

- (void)resourceIntegration:(NSDictionary *)dict {
    if ([dict valueForKey:@"app_code_sp"]) {
        self.appName = [dict valueForKey:@"app_code_sp"];
    }
    self.automaticProperties = [self collectAutomaticProperties];
    
    //add key:app_code_sp
    [self.automaticProperties setValue:self.appName forKey:@"app_code_sp"];
    //add key:source_url_sp
    [self.automaticProperties setValue:[self getForwarkVC] forKey:@"source_url_sp"];
    //add key:landing_page_url_sp
    [self.automaticProperties setValue:[self currentVC] forKey:@"landing_page_url_sp"];
    //add ket:user_id_sp
    NSString *userId = self.loginId ?: self.anonymousId;
    [self.automaticProperties setValue:userId forKey:@"user_id_sp"];
}

//get device type
- (NSString *)deviceModel {
    size_t size;
    sysctlbyname("hw.machine", NULL, &size, NULL, 0);
    char answer[size];
    sysctlbyname("hw.machine", answer, &size, NULL, 0);
    NSString *results = @(answer);
    
    return results;
}

- (void)setAnonymousId:(NSString *)anonymousId {
    _anonymousId = anonymousId;
    // save device Id
    [self saveAnonymousId:anonymousId];
}

- (NSString *)anonymousId {
    if (_anonymousId) {
        return _anonymousId;
    }
    
    //get device id from userDefaults
    _anonymousId = [[NSUserDefaults standardUserDefaults] objectForKey:DggAnalyticsAnonymousId];
    if (_anonymousId) {
        return _anonymousId;
    }
    
    //get IDFA
    Class cls = NSClassFromString(@"ASIdentifierManager");
    if (cls) {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wundeclared-selector"
        //get ASIdentifierManager
        id manager = [cls performSelector:@selector(sharedManager)];
        SEL selector = NSSelectorFromString(@"isAdvertisingTrackingEnabled");
        BOOL (*isAdvertisingTrackingEnabled)(id, SEL) = (BOOL (*)(id, SEL))[manager methodForSelector:selector];
        if (isAdvertisingTrackingEnabled(manager, selector)) {
            //used IDFV for ID
            _anonymousId = [(NSUUID *)[manager performSelector:@selector(advertisingIdentifier)] UUIDString];
        }
#pragma clang diagnostic pop
    }
    if (!_anonymousId) {
        //used IDFV for ID
        _anonymousId = UIDevice.currentDevice.identifierForVendor.UUIDString;
    }
    if (!_anonymousId) {
        //used UUID for ID
        _anonymousId = NSUUID.UUID.UUIDString;
    }
    
    [self saveAnonymousId:_anonymousId];

    return _anonymousId;
}

- (void)saveAnonymousId:(NSString *)anonymousId {
    //save device id
    [[NSUserDefaults standardUserDefaults] setObject:anonymousId forKey:DggAnalyticsAnonymousId];
    [[NSUserDefaults standardUserDefaults] synchronize];
    
    DggAnalyticsKeychainItem *item = [[DggAnalyticsKeychainItem alloc] initWithService:DggAnalyticsKeychainService key:DggAnalyticsAnonymousId];
    if (anonymousId) {
        //save device ID in keychain when value not nil
        [item update:anonymousId];
    } else {
        //delete device ID when value is nil
        [item remove];
    }
}

+ (double)currentTime {
    return [[NSDate date] timeIntervalSince1970] * 1000;
}

+ (double)systemUpTime {
    return NSProcessInfo.processInfo.systemUptime * 1000;
}

- (void)flushByEventCount:(NSUInteger)count background:(BOOL)background {
    if (background) {
        __block BOOL isContinue = YES;
        
        dispatch_sync(dispatch_get_main_queue(), ^{
            //
            isContinue = UIApplication.sharedApplication.backgroundTimeRemaining >= 30;
        });
        if (!isContinue) {
            return;
        }
    }
    
    //local data
    NSArray<NSString *> *events = [self.database selectEventForCount:count];
    
    //return when local data count is 0 or upload fail
    if (events.count == 0 || ![self.network flushEvents:events]) {
        return;
    }
    
    //return when delete fail
    if (![self.database deleteEventsForCount:count]) {
        return;
    }
    
    //upload
    [self flushByEventCount:count background:background];
}

#pragma mark - flushTimer
/**
 cache strategy two
 when a certain time interval, It will upload data
 10 min
 */
- (void)startFlushTimer {
    self.flushTimer = [NSTimer timerWithTimeInterval:600 target:self selector:@selector(flush) userInfo:nil repeats:YES];
    [NSRunLoop.currentRunLoop addTimer:self.flushTimer forMode:NSRunLoopCommonModes];
}

- (void)stopFlushTimer {
    [self.flushTimer invalidate];
    self.flushTimer = nil;
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)printEvent:(NSDictionary *)event {
#if DEBUG
    NSError *error = nil;
    NSData *data = [NSJSONSerialization dataWithJSONObject:event options:NSJSONWritingPrettyPrinted error:&error];
    if (error) {
        return NSLog(@"JSON Serialized Error: %@", error);
    }
    
    NSString *json = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    
    NSLog(@"[Event]: %@", json);
#endif
}

#pragma mark - set get


@end

#pragma mark - Track
@implementation DggAnalyticsSDK (Track)

- (void)track:(NSString *)eventName properties:(nullable NSDictionary  <NSString *, id>*)properties {
    NSMutableDictionary *event = [NSMutableDictionary dictionary];
    //eventName
    event[@"event"] = eventName;
    
    NSMutableDictionary *eventProperties = [NSMutableDictionary dictionary];
    //resource integration
    [self resourceIntegration:properties];
    //Add prefab Properties
    [eventProperties addEntriesFromDictionary:self.automaticProperties];
    //add current properties
    event[@"BusinessSide"] = properties;
    //set event property
    event[@"properties"] = eventProperties;
    
    dispatch_async(self.serialQueue, ^{
        //print event log in terminal(DEBUG ONLY)
        [self printEvent:event];
        
        //insert event to database
        [self.database insertEvent:event];
    });
    
    /**
     cache strategy one
     when local cache achieve this number, It will upload data
    */
    if (self.database.eventCount >= self.flushBulkSize) {
        [self flush];
    }
    
}

@end

#pragma mark - TarckTimer
static NSString * const DggAnalyticsEventBeginKey = @"event_begin";

@implementation DggAnalyticsSDK (Timer)

- (void)trackTimerStart:(NSString *)event {
    self.trackTimer[event] = @{DggAnalyticsEventBeginKey: @([DggAnalyticsSDK systemUpTime])};
}

- (void)trackTimerEnd:(NSString *)event properties:(nullable NSDictionary *)properties {
    NSDictionary *eventTimer = self.trackTimer[event];
    if (!eventTimer) {
        return [self track:event properties:properties];
    }
    
    NSMutableDictionary *p = [NSMutableDictionary dictionaryWithDictionary:properties];
    [self.trackTimer removeObjectForKey:event];
    
    //event start time
    double beginTime = [(NSNumber *)eventTimer[DggAnalyticsEventBeginKey] doubleValue];
    
    //get current time
    double currentTime = [DggAnalyticsSDK systemUpTime];
    
    //event duration
    double eventDuration = currentTime - beginTime;
    
    //set properties
    p[@"event_duration_sp"] = @([[NSString stringWithFormat:@"%.3lf", eventDuration] floatValue]);
    
    [self track:event properties:p];
}

@end
