//
//  DggAnalyticsSDK+coreTelephony.m
//  DggStatisticsSDK
//
//  Created by cass的能源诊断系统 on 2021/10/12.
//

#import "DggAnalyticsSDK+coreTelephony.h"
#import <CoreTelephony/CTTelephonyNetworkInfo.h>
#import <CoreTelephony/CTCarrier.h>

@implementation DggAnalyticsSDK (coreTelephony)

// 获取运营商信息
- (NSString *)getOperatorInfomation {
    CTTelephonyNetworkInfo *info = [[CTTelephonyNetworkInfo alloc] init];
    //NSLog(@"info = %@", info);
    CTCarrier *carrier = [info subscriberCellularProvider];
    //NSLog(@"carrier = %@", carrier);
    if (carrier == nil) {
        return @"不能识别";
    }
    NSString *code = [carrier mobileNetworkCode];
    if (code == nil) {
        return @"不能识别";
    }
    if ([code isEqualToString:@"00"] || [code isEqualToString:@"02"] || [code isEqualToString:@"07"]) {
        return @"移动";
    } else if ([code isEqualToString:@"01"] || [code isEqualToString:@"06"]) {
        return @"联通";
    } else if ([code isEqualToString:@"03"] || [code isEqualToString:@"05"]) {
        return @"电信";
    } else if ([code isEqualToString:@"20"]) {
        return @"铁通";
    }
    return @"不能识别";
}

@end
