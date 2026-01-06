//
//  DggAnalyticsSDK.h
//  DggStatisticsSDK
//
//  Created by 罗展 on 2021/10/12.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface DggAnalyticsSDK : NSObject

/// set AppName
@property (nonatomic, strong) NSString *appName;

/// when local cache achieve this number, It will upload data
@property (nonatomic) NSUInteger flushBulkSize;

/// get instance
+ (instancetype)sharedInstance;

/// initialize SDK then can call 'sharedInstance' to get instance
+ (void)startWithServerURL:(NSString *)urlString;

/**
userLogin，set ID

if value is nil or empty string, SDK will delete loginId
 
@param loginId      userLoginID
*/
- (void)login:(NSString *)loginId;

/**
 upload all local event
 */
- (void)flush;

@end


#pragma mark - Track
@interface DggAnalyticsSDK (Track)
/**
 called Track(event trigger)
 
 properties         NSDictionary
 
 @param eventName        eventName
 @param properties      event property
 */
- (void)track:(NSString *)eventName properties:(nullable NSDictionary  <NSString *, id>*)properties;

@end

#pragma mark - TrackTimer
@interface DggAnalyticsSDK (Timer)

/**
 track Timer strart
 call this method wouldn`t track the event, only timer strart
 */
- (void)trackTimerStart:(NSString *)event;


/**
 track Timer end
 call this method will track event, end timer at the same time
 if call many times will track last call
 if not called start method, then will track once
 
 @param     event                       eventName  same to start eventName
 @param     properties            eventProperties
 */
- (void)trackTimerEnd:(NSString *)event properties:(nullable NSDictionary *)properties;

@end

#pragma mark - webView


NS_ASSUME_NONNULL_END
