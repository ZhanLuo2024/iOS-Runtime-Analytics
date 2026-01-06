//
//  DggAnalyticsNetWork.h
//  DggStatisticsSDK
//
//  Created by cass的能源诊断系统 on 2021/10/15.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface DggAnalyticsNetWork : NSObject

/**
 serverURL
 */
@property (nonatomic, strong) NSURL *serverURL;

/**
 init method
 
 @param serverURL   serverURL
 @return instancetype
 */
- (instancetype)initWithServerURL:(NSURL *)serverURL;

/**
 Data synchronization
 
 @param events   event array
 @return BOOL   return YES when synchronization success
 */
- (BOOL)flushEvents:(NSArray<NSString *> *)events;


/**
used initWithServerURL, this method unavailable
 */
- (instancetype)init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
