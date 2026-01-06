//
//  DggAnalyticsSDK+NavigationStack.m
//  DggStatisticsSDK
//
//  Created by cass的能源诊断系统 on 2021/10/13.
//

#import "DggAnalyticsSDK+NavigationStack.h"

@implementation DggAnalyticsSDK (NavigationStack)

- (NSString *)currentVC {
    UIViewController *vc = [self getCurrentViewController];
    return NSStringFromClass([vc class]);
}

- (NSString *)getForwarkVC {
    UIViewController *landingPageVC = [self getForwardViewController];
    if (NSStringFromClass([landingPageVC class])) {
        return NSStringFromClass([landingPageVC class]);
    } else {
        return nil;
    }
}

- (UIViewController *)getCurrentViewController {
    
    UIViewController *rootViewController = [self getRootViewController];
    
    UIViewController *currentVC = [self getCurrentVCFrom:rootViewController];
    
    return currentVC;
  }

- (UIViewController *)getRootViewController {
    UIViewController *rootViewController = [UIApplication sharedApplication].keyWindow.rootViewController;
    
    return rootViewController;
}

- (UIViewController *)getCurrentVCFrom:(UIViewController *)rootVC
{
    UIViewController *currentVC;
    
    if ([rootVC presentedViewController]) {
        
        rootVC = [rootVC presentedViewController];
    }

    if ([rootVC isKindOfClass:[UITabBarController class]]) {
        
        currentVC = [self getCurrentVCFrom:[(UITabBarController *)rootVC selectedViewController]];
        
    } else if ([rootVC isKindOfClass:[UINavigationController class]]){
        
        currentVC = [self getCurrentVCFrom:[(UINavigationController *)rootVC visibleViewController]];
        
    } else {
        
        currentVC = rootVC;
    }
    
    return currentVC;
}

/**
 get forward view controller
 @return UIViewController*    forward VC
 */
- (UIViewController *)getForwardViewController {
    
    UIViewController *rootViewController = [self getRootViewController];
    
    UIViewController *currentVC = [self getCurrentVCFrom:rootViewController];
    
    NSArray *controllers = [[NSMutableArray alloc] initWithArray:currentVC.navigationController.viewControllers];
    
    if (controllers.count > 1) {
        return controllers[controllers.count - 1];
    } else {
        return nil;
    }
}



@end
