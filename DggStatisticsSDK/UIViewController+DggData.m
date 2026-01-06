//
//  UIViewController+DggData.m
//  DggStatisticsSDK
//
//  Created by cass的能源诊断系统 on 2021/10/12.
//

#import "UIViewController+DggData.h"
#import "NSObject+DggSwizzler.h"
#import "DggAnalyticsSDK.h"

static NSString * const kDggDataWhiteListFileName = @"DggData_white_list";

@implementation UIViewController (DggData)

+ (void)load {
    SEL originalSEL = @selector(viewDidAppear:);
    SEL alternateSEL = @selector(Dggdata_viewDidAppear:);
    [UIViewController DggData_swizzleMethod:originalSEL withMethod:alternateSEL];
}

- (void)Dggdata_viewDidAppear:(BOOL)animated {
    //called original method
    [self Dggdata_viewDidAppear:animated];
    
    //track
    if ([self shouldTrackAppViewScreen]) {
        //set current value
        NSMutableDictionary *properties = [[NSMutableDictionary alloc] init];
        
        //get viewController title
        NSString *title = [self contentFromView:self.navigationItem.titleView];
        if (title.length == 0) {
            title = self.navigationItem.title;
        }
        
        NSString *screenName = [NSString stringWithFormat:@"%@%@",NSStringFromClass([self class]), title];
        [properties setValue:screenName forKey:@"$screen_name"];
        
        //event trigger
//        [[DggAnalyticsSDK sharedInstance] track:@"$AppViewScreen" properties:properties];
    }
}

- (BOOL)shouldTrackAppViewScreen {
    static NSSet *whiteList = nil;
    static dispatch_once_t onceToken;
    
    dispatch_once(&onceToken, ^{
        NSString *path = [[NSBundle bundleForClass:[DggAnalyticsSDK class]] pathForResource:kDggDataWhiteListFileName ofType:@"plist"];
        
        NSArray *classNames = [NSArray arrayWithContentsOfFile:path];
        
        NSMutableSet *set = [NSMutableSet setWithCapacity:classNames.count];
        
        for (NSString *className in classNames) {
            [set addObject:NSClassFromString(className)];
        }
        
        whiteList = [set copy];
    });
    
    for (Class cla in whiteList) {
        if ([self isKindOfClass:cla]) {
            return YES;
        }
    }
    return NO;
}

- (NSString *)contentFromView:(UIView *)rootView {
    if (rootView.isHidden) {
        return nil;
    }

    NSMutableString *elementContent = [NSMutableString string];

    if ([rootView isKindOfClass:[UIButton class]]) {
        UIButton *button = (UIButton *)rootView;
        NSString *title = button.titleLabel.text;
        if (title.length > 0) {
            [elementContent appendString:title];
        }
    } else if ([rootView isKindOfClass:[UILabel class]]) {
        UILabel *label = (UILabel *)rootView;
        NSString *title = label.text;
        if (title.length > 0) {
            [elementContent appendString:title];
        }
    } else if ([rootView isKindOfClass:[UITextView class]]) {
        UITextView *textView = (UITextView *)rootView;
        NSString *title = textView.text;
        if (title.length > 0) {
            [elementContent appendString:title];
        }
    } else {
        NSMutableArray<NSString *> *elementContentArray = [NSMutableArray array];

        for (UIView *subview in rootView.subviews) {
            NSString *temp = [self contentFromView:subview];
            if (temp.length > 0) {
                [elementContentArray addObject:temp];
            }
        }
        if (elementContentArray.count > 0) {
            [elementContent appendString:[elementContentArray componentsJoinedByString:@"-"]];
        }
    }

    return [elementContent copy];
}

@end
