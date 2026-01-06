//
//  DggAnalyticsSDK+NavigationStack.h
//  DggStatisticsSDK
//
//  Created by cass的能源诊断系统 on 2021/10/13.
//

#import <DggStatisticsSDK/DggStatisticsSDK.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface DggAnalyticsSDK (NavigationStack)

/**
 This method will return which active viewController class name
 */
- (NSString *)currentVC;

/**
 This method will return which forward viewController class name of current controller
 */
- (NSString *)getForwarkVC;

@end

NS_ASSUME_NONNULL_END
