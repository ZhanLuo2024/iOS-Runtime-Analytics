//
//  DggAnalyticsNetWork.m
//  DggStatisticsSDK
//
//  Created by cass的能源诊断系统 on 2021/10/15.
//

#import "DggAnalyticsNetWork.h"

@interface DggAnalyticsNetWork () <NSURLSessionDelegate>
/**
 Session task completion call back
*/
typedef void(^URLSessionTaskCompletionHandler)(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error);


@property (nonatomic, strong) NSURLSession *session;

@end

@implementation DggAnalyticsNetWork

- (instancetype)initWithServerURL:(NSURL *)serverURL {
    self = [super init];
    if (self) {
        _serverURL = serverURL;
        
        //set sessionConfiguration
        NSURLSessionConfiguration *configuration = [NSURLSessionConfiguration defaultSessionConfiguration];
        // max connections host
        configuration.HTTPMaximumConnectionsPerHost = 5;
        // time out
        configuration.timeoutIntervalForRequest = 30;
        // allow used cellularAccess
        configuration.allowsCellularAccess = YES;
        
        NSOperationQueue *queue = [[NSOperationQueue alloc] init];
        queue.maxConcurrentOperationCount = 1;
        
        //created urlsession
        _session = [NSURLSession sessionWithConfiguration:configuration delegate:self delegateQueue:queue];
    }
    return self;
}

- (NSString *)buildJSONStringWithEvents:(NSArray<NSString *> *)events {
    return [NSString stringWithFormat:@"[\n%@\n]", [events componentsJoinedByString:@",\n"]];
}

- (NSURLRequest *)buildRequestWithJSONString:(NSString *)json {
    /// creat request
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:self.serverURL];
    /// set request body
    request.HTTPBody = [json dataUsingEncoding:NSUTF8StringEncoding];
    /// request method
    request.HTTPMethod = @"POST";
    /// request head
    [request setValue:@"application/json;charset=UTF-8" forHTTPHeaderField:@"Content-Type"];
    
    return request;
}

- (BOOL)flushEvents:(NSArray<NSString *> *)events {
    NSString *jsonString = [self buildJSONStringWithEvents:events];
    
    // created request
    NSURLRequest *request = [self buildRequestWithJSONString:jsonString];
    
    // upload event
    __block BOOL flushSuccess = NO;
    
    dispatch_semaphore_t flushSemaphore = dispatch_semaphore_create(0);
    URLSessionTaskCompletionHandler handler = ^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
        if (error) {
            NSLog(@"Flush events error: %@", error);
            dispatch_semaphore_signal(flushSemaphore);
            return;
        }
        //
        NSInteger statusCode = [(NSHTTPURLResponse *)response statusCode];
        // return success when code 2XX
        if (statusCode >= 200 && statusCode < 300) {
            NSLog(@"Flush events success: %@", jsonString);
            flushSuccess = YES;
        } else {
            NSString *desc = [NSString stringWithFormat:@"Flush events error, statusCode: %d, events: %@", (int)statusCode, jsonString];
            NSLog(@"%@", desc);
        }
        dispatch_semaphore_signal(flushSemaphore);
    };

    NSURLSessionDataTask *task = [self.session dataTaskWithRequest:request completionHandler:handler];
    [task resume];

    dispatch_semaphore_wait(flushSemaphore, DISPATCH_TIME_FOREVER);

    return flushSuccess;
}

@end
