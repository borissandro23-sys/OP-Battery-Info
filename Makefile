ARCHS = arm64
TARGET = iphone:clang:latest:14.0

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = OPBatteryInfo
OPBatteryInfo_FILES = Tweak.xm BatteryData.m
OPBatteryInfo_CFLAGS = -fobjc-arc -Wall
OPBatteryInfo_FRAMEWORKS = UIKit IOKit
OPBatteryInfo_PRIVATE_FRAMEWORKS = Preferences

INSTALL_TARGET_PROCESSES = Preferences

include $(THEOS_MAKE_PATH)/tweak.mk
