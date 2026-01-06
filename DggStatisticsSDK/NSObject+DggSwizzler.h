//
//  NSObject+DggSwizzler.h
//  DggStatisticsSDK
//
//  Created by cass的能源诊断系统 on 2021/10/12.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSObject (DggSwizzler)

/**
 swizzler methods
 
 @param originalSEL     original method
 @param alternateSEL    alternate method
 */
+ (BOOL)DggData_swizzleMethod:(SEL)originalSEL withMethod:(SEL)alternateSEL;

@end

NS_ASSUME_NONNULL_END
