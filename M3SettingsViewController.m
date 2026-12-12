#import "M3SettingsViewController.h"

static NSString *const kModName = @"MyTikTokMod";

#pragma mark - Material 3 colors (baseline scheme, light / dark)

static UIColor *M3(NSUInteger light, NSUInteger dark) {
    return [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *t) {
        NSUInteger h = (t.userInterfaceStyle == UIUserInterfaceStyleDark) ? dark : light;
        return [UIColor colorWithRed:((h >> 16) & 0xFF) / 255.0
                               green:((h >> 8) & 0xFF) / 255.0
                                blue:(h & 0xFF) / 255.0
                               alpha:1.0];
    }];
}

#define M3Primary            M3(0x6750A4, 0xD0BCFF)
#define M3OnPrimary          M3(0xFFFFFF, 0x381E72)
#define M3PrimaryContainer   M3(0xEADDFF, 0x4F378B)
#define M3OnPrimaryContainer M3(0x21005D, 0xEADDFF)
#define M3SecContainer       M3(0xE8DEF8, 0x4A4458)
#define M3OnSecContainer     M3(0x1D192B, 0xE8DEF8)
#define M3Surface            M3(0xFEF7FF, 0x141218)
#define M3SurfaceContainer   M3(0xF3EDF7, 0x211F26)
#define M3SurfaceHighest     M3(0xE6E0E9, 0x36343B)
#define M3OnSurface          M3(0x1D1B20, 0xE6E0E9)
#define M3OnSurfaceVariant   M3(0x49454F, 0xCAC4D0)
#define M3Outline            M3(0x79747E, 0x938F99)
#define M3OutlineVariant     M3(0xCAC4D0, 0x49454F)

#pragma mark - Settings definition

// key читается в хуках так: [[NSUserDefaults standardUserDefaults] boolForKey:@"mm_hide_ads"]
static NSArray<NSDictionary *> *M3Sections(void) {
    return @[
        @{ @"title": @"Лента", @"items": @[
            @{ @"key": @"mm_hide_ads",     @"title": @"Скрывать рекламу",   @"sub": @"Убирает рекламные видео из ленты",  @"icon": @"nosign",                            @"def": @YES },
            @{ @"key": @"mm_auto_next",    @"title": @"Автопролистывание",   @"sub": @"Следующее видео после окончания",   @"icon": @"arrow.down.circle",                 @"def": @NO  },
            @{ @"key": @"mm_progress_bar", @"title": @"Полоса прогресса",    @"sub": @"Показывать время и перемотку",      @"icon": @"slider.horizontal.below.rectangle", @"def": @YES },
        ]},
        @{ @"title": @"Скачивание", @"items": @[
            @{ @"key": @"mm_dl_button",    @"title": @"Кнопка скачивания",   @"sub": @"Добавляет кнопку на видео",         @"icon": @"arrow.down.to.line",                @"def": @YES },
            @{ @"key": @"mm_dl_hd",        @"title": @"HD качество",         @"sub": @"Лучшее доступное качество",         @"icon": @"sparkles",                          @"def": @NO  },
        ]},
        @{ @"title": @"Приватность", @"items": @[
            @{ @"key": @"mm_confirm_like", @"title": @"Подтверждать лайк",   @"sub": @"Защита от случайных лайков",        @"icon": @"hand.thumbsup",                     @"def": @NO  },
            @{ @"key": @"mm_app_lock",     @"title": @"Блокировка приложения", @"sub": @"Face ID / код-пароль при входе",  @"icon": @"lock",                              @"def": @NO  },
        ]},
    ];
}

#pragma mark - M3Switch (52x32 track, thumb 16 → 24 → 28 pressed)

@interface M3Switch : UIControl
@property (nonatomic, assign) BOOL on;
- (void)setOn:(BOOL)on animated:(BOOL)animated;
- (void)setPressed:(BOOL)pressed;
@end

@implementation M3Switch {
    UIView *_track;
    UIView *_thumb;
    BOOL _pressed;
}

- (instancetype)init {
    self = [super initWithFrame:CGRectMake(0, 0, 52, 32)];
    if (self) {
        self.userInteractionEnabled = NO;
        _track = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 52, 32)];
        _track.layer.cornerRadius = 16;
        _track.layer.borderWidth = 2;
        [self addSubview:_track];
        _thumb = [UIView new];
        [self addSubview:_thumb];
        [self applyAnimated:NO];
    }
    return self;
}

- (CGSize)intrinsicContentSize { return CGSizeMake(52, 32); }

- (void)setOn:(BOOL)on { [self setOn:on animated:NO]; }

- (void)setOn:(BOOL)on animated:(BOOL)animated {
    _on = on;
    [self applyAnimated:animated];
}

- (void)setPressed:(BOOL)pressed {
    _pressed = pressed;
    [self applyAnimated:YES];
}

- (void)traitCollectionDidChange:(UITraitCollection *)previous {
    [super traitCollectionDidChange:previous];
    [self applyAnimated:NO];
}

- (void)applyAnimated:(BOOL)animated {
    CGFloat d = _pressed ? 28 : (_on ? 24 : 16);
    void (^apply)(void) = ^{
        self->_thumb.bounds = CGRectMake(0, 0, d, d);
        self->_thumb.center = CGPointMake(self->_on ? 36 : 16, 16);
        self->_thumb.layer.cornerRadius = d / 2;
        self->_thumb.backgroundColor = self->_on ? M3OnPrimary : M3Outline;
        self->_track.backgroundColor = self->_on ? M3Primary : M3SurfaceHighest;
        UIColor *border = self->_on ? M3Primary : M3Outline;
        self->_track.layer.borderColor = [border resolvedColorWithTraitCollection:self.traitCollection].CGColor;
    };
    if (animated) {
        [UIView animateWithDuration:0.3 delay:0 usingSpringWithDamping:0.8 initialSpringVelocity:0
                            options:UIViewAnimationOptionBeginFromCurrentState
                         animations:apply completion:nil];
    } else {
        apply();
    }
}
@end

#pragma mark - M3SwitchRow (list item: icon + headline + supporting text + switch)

@interface M3SwitchRow : UIControl
- (instancetype)initWithItem:(NSDictionary *)item;
- (void)resetToDefaultAnimated:(BOOL)animated;
@end

@implementation M3SwitchRow {
    M3Switch *_sw;
    NSString *_key;
    BOOL _def;
}

- (instancetype)initWithItem:(NSDictionary *)item {
    self = [super initWithFrame:CGRectZero];
    if (!self) return nil;

    _key = item[@"key"];
    _def = [item[@"def"] boolValue];
    NSUserDefaults *ud = NSUserDefaults.standardUserDefaults;
    BOOL on = [ud objectForKey:_key] ? [ud boolForKey:_key] : _def;

    UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:20 weight:UIImageSymbolWeightRegular];
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:item[@"icon"] withConfiguration:cfg]];
    icon.tintColor = M3OnSurfaceVariant;
    icon.contentMode = UIViewContentModeCenter;
    [icon.widthAnchor constraintEqualToConstant:24].active = YES;
    [icon.heightAnchor constraintEqualToConstant:24].active = YES;

    UILabel *title = [UILabel new];
    title.text = item[@"title"];
    title.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
    title.textColor = M3OnSurface;
    title.numberOfLines = 0;

    UIStackView *labels = [[UIStackView alloc] initWithArrangedSubviews:@[title]];
    labels.axis = UILayoutConstraintAxisVertical;
    labels.spacing = 2;
    if ([item[@"sub"] length]) {
        UILabel *sub = [UILabel new];
        sub.text = item[@"sub"];
        sub.font = [UIFont systemFontOfSize:14];
        sub.textColor = M3OnSurfaceVariant;
        sub.numberOfLines = 0;
        [labels addArrangedSubview:sub];
    }

    _sw = [M3Switch new];
    _sw.on = on;
    [_sw setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [_sw setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];

    UIStackView *h = [[UIStackView alloc] initWithArrangedSubviews:@[icon, labels, _sw]];
    h.axis = UILayoutConstraintAxisHorizontal;
    h.alignment = UIStackViewAlignmentCenter;
    h.spacing = 16;
    h.userInteractionEnabled = NO;
    h.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:h];
    [NSLayoutConstraint activateConstraints:@[
        [h.topAnchor constraintEqualToAnchor:self.topAnchor constant:14],
        [h.bottomAnchor constraintEqualToAnchor:self.bottomAnchor constant:-14],
        [h.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:20],
        [h.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-20],
    ]];

    self.isAccessibilityElement = YES;
    self.accessibilityTraits = UIAccessibilityTraitButton;
    self.accessibilityLabel = item[@"title"];
    self.accessibilityValue = on ? @"Вкл" : @"Выкл";

    [self addTarget:self action:@selector(toggle) forControlEvents:UIControlEventTouchUpInside];
    return self;
}

// state layer: onSurface с прозрачностью 10% при нажатии
- (void)setHighlighted:(BOOL)highlighted {
    [super setHighlighted:highlighted];
    [UIView animateWithDuration:0.15 animations:^{
        self.backgroundColor = highlighted ? [M3OnSurface colorWithAlphaComponent:0.10] : UIColor.clearColor;
    }];
    [_sw setPressed:highlighted];
}

- (void)toggle {
    BOOL v = !_sw.on;
    [self setValue:v animated:YES];
    UIImpactFeedbackGenerator *g = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight];
    [g impactOccurred];
}

- (void)setValue:(BOOL)v animated:(BOOL)animated {
    [_sw setOn:v animated:animated];
    [NSUserDefaults.standardUserDefaults setBool:v forKey:_key];
    self.accessibilityValue = v ? @"Вкл" : @"Выкл";
}

- (void)resetToDefaultAnimated:(BOOL)animated {
    [self setValue:_def animated:animated];
}
@end

#pragma mark - Screen

@interface M3SettingsViewController ()
@property (nonatomic, strong) NSMutableArray<M3SwitchRow *> *rows;
@end

@implementation M3SettingsViewController

+ (void)registerDefaults {
    NSMutableDictionary *d = [NSMutableDictionary dictionary];
    for (NSDictionary *section in M3Sections()) {
        for (NSDictionary *item in section[@"items"]) d[item[@"key"]] = item[@"def"];
    }
    [NSUserDefaults.standardUserDefaults registerDefaults:d];
}

+ (void)presentFrom:(UIViewController *)presenter {
    M3SettingsViewController *vc = [M3SettingsViewController new];
    vc.modalPresentationStyle = UIModalPresentationPageSheet;
    [presenter presentViewController:vc animated:YES completion:nil];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.rows = [NSMutableArray array];
    self.view.backgroundColor = M3Surface;

    UIScrollView *scroll = [UIScrollView new];
    scroll.translatesAutoresizingMaskIntoConstraints = NO;
    scroll.alwaysBounceVertical = YES;
    [self.view addSubview:scroll];
    [NSLayoutConstraint activateConstraints:@[
        [scroll.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [scroll.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [scroll.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [scroll.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
    ]];

    UIStackView *stack = [UIStackView new];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 8;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [scroll addSubview:stack];
    UILayoutGuide *c = scroll.contentLayoutGuide;
    UILayoutGuide *f = scroll.frameLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [c.widthAnchor constraintEqualToAnchor:f.widthAnchor],
        [stack.topAnchor constraintEqualToAnchor:c.topAnchor constant:8],
        [stack.bottomAnchor constraintEqualToAnchor:c.bottomAnchor constant:-40],
        [stack.leadingAnchor constraintEqualToAnchor:c.leadingAnchor constant:16],
        [stack.trailingAnchor constraintEqualToAnchor:c.trailingAnchor constant:-16],
    ]];

    // top app bar: кнопка закрытия + большой заголовок
    [stack addArrangedSubview:[self closeButtonRow]];
    UILabel *title = [UILabel new];
    title.text = @"Настройки";
    title.font = [UIFont systemFontOfSize:32 weight:UIFontWeightRegular];
    title.textColor = M3OnSurface;
    [stack addArrangedSubview:title];
    [stack setCustomSpacing:16 afterView:title];

    [stack addArrangedSubview:[self heroCard]];

    for (NSDictionary *section in M3Sections()) {
        UIView *header = [self sectionHeader:section[@"title"]];
        [stack setCustomSpacing:20 afterView:stack.arrangedSubviews.lastObject];
        [stack addArrangedSubview:header];
        NSMutableArray<M3SwitchRow *> *sectionRows = [NSMutableArray array];
        for (NSDictionary *item in section[@"items"]) {
            M3SwitchRow *row = [[M3SwitchRow alloc] initWithItem:item];
            [self.rows addObject:row];
            [sectionRows addObject:row];
        }
        [stack addArrangedSubview:[self cardWithRows:sectionRows]];
    }

    // filled tonal button
    UIButton *reset = [UIButton buttonWithType:UIButtonTypeCustom];
    [reset setTitle:@"Сбросить настройки" forState:UIControlStateNormal];
    [reset setTitleColor:M3OnSecContainer forState:UIControlStateNormal];
    reset.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    reset.backgroundColor = M3SecContainer;
    reset.layer.cornerRadius = 24;
    [reset.heightAnchor constraintEqualToConstant:48].active = YES;
    [reset addTarget:self action:@selector(resetTapped) forControlEvents:UIControlEventTouchUpInside];
    [stack setCustomSpacing:24 afterView:stack.arrangedSubviews.lastObject];
    [stack addArrangedSubview:reset];
}

#pragma mark Building blocks

- (UIView *)closeButtonRow {
    UIView *wrap = [UIView new];
    UIButton *close = [UIButton buttonWithType:UIButtonTypeCustom];
    UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:20 weight:UIImageSymbolWeightRegular];
    [close setImage:[UIImage systemImageNamed:@"xmark" withConfiguration:cfg] forState:UIControlStateNormal];
    close.tintColor = M3OnSurfaceVariant;
    close.translatesAutoresizingMaskIntoConstraints = NO;
    close.accessibilityLabel = @"Закрыть";
    [close addTarget:self action:@selector(closeTapped) forControlEvents:UIControlEventTouchUpInside];
    [wrap addSubview:close];
    [NSLayoutConstraint activateConstraints:@[
        [close.leadingAnchor constraintEqualToAnchor:wrap.leadingAnchor],
        [close.topAnchor constraintEqualToAnchor:wrap.topAnchor],
        [close.bottomAnchor constraintEqualToAnchor:wrap.bottomAnchor],
        [close.widthAnchor constraintEqualToConstant:48],
        [close.heightAnchor constraintEqualToConstant:48],
    ]];
    return wrap;
}

- (UIView *)heroCard {
    UIView *card = [UIView new];
    card.backgroundColor = M3PrimaryContainer;
    card.layer.cornerRadius = 28;

    UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:28 weight:UIImageSymbolWeightRegular];
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"sparkles" withConfiguration:cfg]];
    icon.tintColor = M3OnPrimaryContainer;
    icon.contentMode = UIViewContentModeLeft;

    UILabel *name = [UILabel new];
    name.text = kModName;
    name.font = [UIFont systemFontOfSize:22 weight:UIFontWeightMedium];
    name.textColor = M3OnPrimaryContainer;

    UILabel *ver = [UILabel new];
    ver.text = @"Версия 1.0 · личный проект";
    ver.font = [UIFont systemFontOfSize:14];
    ver.textColor = [M3OnPrimaryContainer colorWithAlphaComponent:0.8];

    UIStackView *s = [[UIStackView alloc] initWithArrangedSubviews:@[icon, name, ver]];
    s.axis = UILayoutConstraintAxisVertical;
    s.spacing = 6;
    s.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:s];
    [NSLayoutConstraint activateConstraints:@[
        [s.topAnchor constraintEqualToAnchor:card.topAnchor constant:24],
        [s.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-24],
        [s.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:24],
        [s.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-24],
    ]];
    return card;
}

- (UIView *)sectionHeader:(NSString *)text {
    UIView *wrap = [UIView new];
    UILabel *l = [UILabel new];
    l.text = text;
    l.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    l.textColor = M3Primary;
    l.translatesAutoresizingMaskIntoConstraints = NO;
    [wrap addSubview:l];
    [NSLayoutConstraint activateConstraints:@[
        [l.topAnchor constraintEqualToAnchor:wrap.topAnchor constant:4],
        [l.bottomAnchor constraintEqualToAnchor:wrap.bottomAnchor constant:-4],
        [l.leadingAnchor constraintEqualToAnchor:wrap.leadingAnchor constant:12],
        [l.trailingAnchor constraintEqualToAnchor:wrap.trailingAnchor],
    ]];
    return wrap;
}

- (UIView *)divider {
    UIView *wrap = [UIView new];
    UIView *line = [UIView new];
    line.backgroundColor = M3OutlineVariant;
    line.translatesAutoresizingMaskIntoConstraints = NO;
    [wrap addSubview:line];
    [NSLayoutConstraint activateConstraints:@[
        [line.topAnchor constraintEqualToAnchor:wrap.topAnchor],
        [line.bottomAnchor constraintEqualToAnchor:wrap.bottomAnchor],
        [line.leadingAnchor constraintEqualToAnchor:wrap.leadingAnchor constant:60],
        [line.trailingAnchor constraintEqualToAnchor:wrap.trailingAnchor constant:-20],
        [wrap.heightAnchor constraintEqualToConstant:1],
    ]];
    return wrap;
}

- (UIView *)cardWithRows:(NSArray<M3SwitchRow *> *)rows {
    UIView *card = [UIView new];
    card.backgroundColor = M3SurfaceContainer;
    card.layer.cornerRadius = 24;
    card.clipsToBounds = YES;

    UIStackView *s = [UIStackView new];
    s.axis = UILayoutConstraintAxisVertical;
    s.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:s];
    [NSLayoutConstraint activateConstraints:@[
        [s.topAnchor constraintEqualToAnchor:card.topAnchor],
        [s.bottomAnchor constraintEqualToAnchor:card.bottomAnchor],
        [s.leadingAnchor constraintEqualToAnchor:card.leadingAnchor],
        [s.trailingAnchor constraintEqualToAnchor:card.trailingAnchor],
    ]];
    for (NSUInteger i = 0; i < rows.count; i++) {
        if (i > 0) [s addArrangedSubview:[self divider]];
        [s addArrangedSubview:rows[i]];
    }
    return card;
}

#pragma mark Actions

- (void)closeTapped {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)resetTapped {
    for (M3SwitchRow *r in self.rows) [r resetToDefaultAnimated:YES];
    UINotificationFeedbackGenerator *g = [UINotificationFeedbackGenerator new];
    [g notificationOccurred:UINotificationFeedbackTypeSuccess];
    [self showSnackbar:@"Настройки сброшены"];
}

// M3 snackbar: inverse surface, радиус 4
- (void)showSnackbar:(NSString *)text {
    UIView *bar = [UIView new];
    bar.backgroundColor = M3(0x322F35, 0xE6E0E9);
    bar.layer.cornerRadius = 4;
    bar.alpha = 0;
    bar.translatesAutoresizingMaskIntoConstraints = NO;

    UILabel *l = [UILabel new];
    l.text = text;
    l.font = [UIFont systemFontOfSize:14];
    l.textColor = M3(0xF5EFF7, 0x322F35);
    l.numberOfLines = 0;
    l.translatesAutoresizingMaskIntoConstraints = NO;
    [bar addSubview:l];

    [self.view addSubview:bar];
    UILayoutGuide *g = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [l.topAnchor constraintEqualToAnchor:bar.topAnchor constant:14],
        [l.bottomAnchor constraintEqualToAnchor:bar.bottomAnchor constant:-14],
        [l.leadingAnchor constraintEqualToAnchor:bar.leadingAnchor constant:16],
        [l.trailingAnchor constraintEqualToAnchor:bar.trailingAnchor constant:-16],
        [bar.leadingAnchor constraintEqualToAnchor:g.leadingAnchor constant:16],
        [bar.trailingAnchor constraintEqualToAnchor:g.trailingAnchor constant:-16],
        [bar.bottomAnchor constraintEqualToAnchor:g.bottomAnchor constant:-16],
    ]];

    [UIView animateWithDuration:0.2 animations:^{ bar.alpha = 1; }];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [UIView animateWithDuration:0.2 animations:^{ bar.alpha = 0; }
                         completion:^(BOOL done) { [bar removeFromSuperview]; }];
    });
}

@end
