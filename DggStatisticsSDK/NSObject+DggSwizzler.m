//
//  NSObject+DggSwizzler.m
//  DggStatisticsSDK
//
//  Created by cass的能源诊断系统 on 2021/10/12.
//

#import "NSObject+DggSwizzler.h"
#import <objc/runtime.h>
#import <objc/message.h>

@implementation NSObject (DggSwizzler)

+ (BOOL)DggData_swizzleMethod:(SEL)originalSEL withMethod:(SEL)alternateSEL {
    //get originalMethod
    Method originalMethod = class_getInstanceMethod(self, originalSEL);
    
    //return No when originalMethod doesn`t exist
    if (!originalMethod) {
        return NO;
    }
    
    //get alternateMethod
    Method alternateMethod = class_getInstanceMethod(self, alternateSEL);
    
    if (!alternateMethod) {
        return NO;
    }
    
    method_exchangeImplementations(originalMethod, alternateMethod);
    
    //return YES when methods swizzle success
    return YES;
}

@end
