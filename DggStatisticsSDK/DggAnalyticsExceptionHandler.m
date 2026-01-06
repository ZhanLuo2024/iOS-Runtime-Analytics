//
//  DggAnalyticsExceptionHandler.m
//  DggStatisticsSDK
//
//  Created by cass的能源诊断系统 on 2021/10/18.
//

#import "DggAnalyticsExceptionHandler.h"
#import "DggAnalyticsSDK.h"

static NSString * const DggDataSignalExceptionHandlerName = @"SignalExceptionHandler";
static NSString * const DggDataSignalExceptionHandlerUserInfo = @"SignalExceptionHandlerUserInfo";

@interface DggAnalyticsExceptionHandler ()

@property (nonatomic) NSUncaughtExceptionHandler *previousExceptionHandler;

@end

@implementation DggAnalyticsExceptionHandler

+ (instancetype)sharedInstance {
    static DggAnalyticsExceptionHandler *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[DggAnalyticsExceptionHandler alloc] init];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _previousExceptionHandler = NSGetUncaughtExceptionHandler();
        NSSetUncaughtExceptionHandler(&dggdata_uncaught_exception_handler);
        
        struct sigaction sig;
        /// initiazed  signal
        sigemptyset(&sig.sa_mask);
        /// Incoming parameters
        sig.sa_flags = SA_SIGINFO;
        /// set call back method
        sig.sa_sigaction = &dggdata_signal_exception_handler;
        /// define collect signal type
        int signals[] = {SIGILL, SIGABRT, SIGBUS, SIGFPE, SIGSEGV};
        for (int i = 0; i < sizeof(signals) / sizeof(int); i++) {
            /// regist signal
            int err = sigaction(signals[i], &sig, NULL);
            if (err) {
                NSLog(@"Errored while trying to set up sigaction for signal %d", signals[i]);
            }
        }
    }
    return self;
}

static void dggdata_signal_exception_handler(int sig, struct __siginfo *info, void *context) {
    NSDictionary *userInfo = @{DggDataSignalExceptionHandlerUserInfo:@(sig)};
    NSString *reason = [NSString stringWithFormat:@"Signal %d was raised.", sig];
    
    /// created object that collect all the exception
    NSException *exception = [NSException exceptionWithName:DggDataSignalExceptionHandlerName reason:reason userInfo:userInfo];
    
    DggAnalyticsExceptionHandler *handler = [DggAnalyticsExceptionHandler sharedInstance];
    [handler trackAppCrashedWithException:exception];
}

static void dggdata_uncaught_exception_handler(NSException *exception) {
    [[DggAnalyticsExceptionHandler sharedInstance] trackAppCrashedWithException:exception];
    
    NSUncaughtExceptionHandler *handle = [DggAnalyticsExceptionHandler sharedInstance].previousExceptionHandler;
    if (handle) {
        handle(exception);
    }
}

- (void)trackAppCrashedWithException:(NSException *)exception {
    NSMutableDictionary *properties = [NSMutableDictionary dictionary];
    /// exception name
    NSString *name = [exception name];
    /// reason
    NSString *reason = [exception reason];
    /// information
    NSArray *stacks = [exception callStackSymbols];
    /// assembly all the exception infomation
    NSString *exceptionInfo = [NSString stringWithFormat:@"Exception name: %@\nException reason: %@\nException stack: %@", name, reason, stacks];
    /// set crashed reason
    properties[@"AppCrashed"] = exceptionInfo;
    
    [[DggAnalyticsSDK sharedInstance] track:@"AppCrashed" properties:properties];
    
    /// report AppEnd event
    dispatch_block_t trackAppEndBlock = ^{
        /// check app running status
        if (UIApplication.sharedApplication.applicationState == UIApplicationStateActive) {
            /// event trigger
            [[DggAnalyticsSDK sharedInstance] track:@"$AppEnd" properties:nil];
        }
    };
    
    /// get mian thread
    dispatch_queue_t mainQueue = dispatch_get_main_queue();
    /// check thread than is main or not
    if (strcmp(dispatch_queue_get_label(DISPATCH_CURRENT_QUEUE_LABEL), dispatch_queue_get_label(mainQueue)) == 0) {
        ///  call block
        trackAppEndBlock();
    } else {
        /// synchronization call  block  when it`s not main thread
        dispatch_sync(mainQueue, trackAppEndBlock);
    }
    
    /// get SDK queue
    dispatch_queue_t serialQueue = [[DggAnalyticsSDK sharedInstance] valueForKey:@"serialQueue"];
    /// block mian thread
    dispatch_sync(serialQueue, ^{});
    
    dispatch_queue_t databaseQueue = [[DggAnalyticsSDK sharedInstance] valueForKey:@"database.queue"];
    /// block mian thread
    dispatch_sync(databaseQueue, ^{});
    
    NSSetUncaughtExceptionHandler(NULL);
    
    int signals[] = {SIGILL, SIGABRT, SIGBUS, SIGFPE, SIGSEGV};
    for (int i = 0; i < sizeof(signals) / sizeof(int); i++) {
        signal(signals[i], SIG_DFL);
    }
}

@end
