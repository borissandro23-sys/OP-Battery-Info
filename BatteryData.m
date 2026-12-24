#import "BatteryData.h"
#import <IOKit/IOKitLib.h>

static NSNumber *OPNumberFromDictionary(NSDictionary *dict, NSArray<NSString *> *keys) {
    for (NSString *key in keys) {
        id value = dict[key];
        if ([value isKindOfClass:NSNumber.class]) return value;
    }
    return nil;
}

@implementation OPBatteryData {
    NSInteger _designCapacity;
    NSInteger _fullChargeCapacity;
    NSInteger _currentCapacity;
    NSInteger _cycleCount;
    BOOL _available;
}

+ (instancetype)currentData {
    OPBatteryData *data = [OPBatteryData new];
    NSArray<NSString *> *services = @[@"AppleSmartBattery", @"AppleARMPMUCharger"];

    for (NSString *serviceName in services) {
        io_service_t service = IOServiceGetMatchingService(
            kIOMasterPortDefault, IOServiceMatching(serviceName.UTF8String)
        );
        if (!service) continue;

        CFMutableDictionaryRef properties = NULL;
        kern_return_t result = IORegistryEntryCreateCFProperties(
            service, &properties, kCFAllocatorDefault, 0
        );
        IOObjectRelease(service);
        if (result != KERN_SUCCESS || !properties) continue;

        NSDictionary *dict = CFBridgingRelease(properties);
        NSDictionary *batteryData = [dict[@"BatteryData"] isKindOfClass:NSDictionary.class]
            ? dict[@"BatteryData"] : dict;

        NSNumber *design = OPNumberFromDictionary(batteryData, @[@"DesignCapacity"]);
        NSNumber *full = OPNumberFromDictionary(
            batteryData, @[@"NominalChargeCapacity", @"AppleRawMaxCapacity", @"FullChargeCapacity"]
        );
        NSNumber *current = OPNumberFromDictionary(
            batteryData, @[@"AppleRawCurrentCapacity", @"RemainingCapacity", @"CurrentCapacity"]
        );
        NSNumber *cycles = OPNumberFromDictionary(batteryData, @[@"CycleCount"]);

        if (design || full || current || cycles) {
            data->_designCapacity = design.integerValue;
            data->_fullChargeCapacity = full.integerValue;
            data->_currentCapacity = current.integerValue;
            data->_cycleCount = cycles.integerValue;
            data->_available = YES;
            break;
        }
    }
    return data;
}

- (NSInteger)designCapacity { return _designCapacity; }
- (NSInteger)fullChargeCapacity { return _fullChargeCapacity; }
- (NSInteger)currentCapacity { return _currentCapacity; }
- (NSInteger)cycleCount { return _cycleCount; }
- (BOOL)available { return _available; }

- (NSString *)healthText {
    if (_designCapacity <= 0 || _fullChargeCapacity <= 0) return @"Недоступно";
    double value = ((double)_fullChargeCapacity / (double)_designCapacity) * 100.0;
    return [NSString stringWithFormat:@"%.2f%%", value];
}

- (UIColor *)healthColor {
    if (_designCapacity <= 0 || _fullChargeCapacity <= 0) return UIColor.secondaryLabelColor;
    double value = ((double)_fullChargeCapacity / (double)_designCapacity) * 100.0;

    if (value > 85.0) return UIColor.systemGreenColor;
    if (value >= 80.0) return UIColor.systemYellowColor;
    if (value >= 50.0) return UIColor.systemOrangeColor;
    return UIColor.systemRedColor;
}

- (NSString *)wearText {
    if (_designCapacity <= 0 || _fullChargeCapacity <= 0) return @"Недоступно";
    NSInteger lost = MAX(0, _designCapacity - _fullChargeCapacity);
    return [NSString stringWithFormat:@"%ld mAh (%.2f%%)",
        (long)lost, ((double)lost / (double)_designCapacity) * 100.0];
}
@end
