TARGET := iphone:clang:latest:14.0
ARCHS = arm64
INSTALL_TARGET_PROCESSES = TikTok

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = MyTikTokMod

MyTikTokMod_FILES = Tweak.x M3SettingsViewController.m
MyTikTokMod_FRAMEWORKS = UIKit Foundation
MyTikTokMod_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/tweak.mk
