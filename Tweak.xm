#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import "BatteryData.h"

%group OPBatteryInfo
%hook PSListController

- (NSArray *)specifiers {
    NSArray *original = %orig;
    if (![original isKindOfClass:NSArray.class]) return original;

    NSString *className = NSStringFromClass([(NSObject *)self class]);
    if ([className rangeOfString:@"BatteryHealth" options:NSCaseInsensitiveSearch].location == NSNotFound) {
        return original;
    }

    // Confirm the private iOS 15 controller before inserting rows.
    // This diagnostic stage avoids changing unrelated Settings pages.
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        OPBatteryData *data = [OPBatteryData currentData];
        NSLog(@"[OPBatteryInfo] %@; available=%d; health=%@; cycles=%ld",
              className, data.available, data.healthText, (long)data.cycleCount);
    });
    return original;
}
%end
%end

%ctor {
    @autoreleasepool {
        if (NSClassFromString(@"PSListController")) {
            %init(OPBatteryInfo);
            NSLog(@"[OPBatteryInfo] Loaded in Settings");
        }
    }
}
