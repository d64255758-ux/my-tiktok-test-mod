#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import "M3SettingsViewController.h"

static UIViewController *MMTopController(void) {
    UIWindow *win = nil;
    for (UIScene *sc in UIApplication.sharedApplication.connectedScenes) {
        if ([sc isKindOfClass:UIWindowScene.class] && sc.activationState == UISceneActivationStateForegroundActive) {
            for (UIWindow *w in ((UIWindowScene *)sc).windows) {
                if (w.isKeyWindow) { win = w; break; }
            }
        }
    }
    UIViewController *vc = win.rootViewController;
    while (vc.presentedViewController) vc = vc.presentedViewController;
    return vc;
}

@interface MMGestureHandler : NSObject
+ (instancetype)shared;
- (void)onLongPress:(UILongPressGestureRecognizer *)g;
@end

@implementation MMGestureHandler
+ (instancetype)shared {
    static MMGestureHandler *s; static dispatch_once_t once;
    dispatch_once(&once, ^{ s = [MMGestureHandler new]; });
    return s;
}
- (void)onLongPress:(UILongPressGestureRecognizer *)g {
    if (g.state != UIGestureRecognizerStateBegan) return;
    UIViewController *top = MMTopController();
    if (!top || [top isKindOfClass:M3SettingsViewController.class]) return;
    [M3SettingsViewController presentFrom:top];
}
@end

// Открыть меню: долгое нажатие тремя пальцами на экране
%hook UIWindow
- (void)becomeKeyWindow {
    %orig;
    static const void *kKey = &kKey;
    if (objc_getAssociatedObject(self, kKey)) return;
    objc_setAssociatedObject(self, kKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    UILongPressGestureRecognizer *g = [[UILongPressGestureRecognizer alloc]
        initWithTarget:[MMGestureHandler shared] action:@selector(onLongPress:)];
    g.numberOfTouchesRequired = 3;
    g.minimumPressDuration = 0.8;
    g.cancelsTouchesInView = NO;
    [self addGestureRecognizer:g];
}
%end

%ctor {
    [M3SettingsViewController registerDefaults];
}
