#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

@interface OPBatteryData : NSObject
@property(nonatomic, readonly) NSInteger designCapacity;
@property(nonatomic, readonly) NSInteger fullChargeCapacity;
@property(nonatomic, readonly) NSInteger currentCapacity;
@property(nonatomic, readonly) NSInteger cycleCount;
@property(nonatomic, readonly) BOOL available;
+ (instancetype)currentData;
- (NSString *)healthText;
- (UIColor *)healthColor;
- (NSString *)wearText;
@end
