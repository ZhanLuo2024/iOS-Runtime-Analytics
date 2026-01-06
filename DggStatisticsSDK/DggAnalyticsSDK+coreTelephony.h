//
//  DggAnalyticsSDK+coreTelephony.h
//  DggStatisticsSDK
//
//  Created by cass的能源诊断系统 on 2021/10/12.
//

#import <DggStatisticsSDK/DggStatisticsSDK.h>

NS_ASSUME_NONNULL_BEGIN

@interface DggAnalyticsSDK (coreTelephony)
/**
 get SIM cark information
 
 @return continue information
*/
- (NSString *)getOperatorInfomation;

@end

NS_ASSUME_NONNULL_END
