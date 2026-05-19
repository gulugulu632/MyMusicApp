//
//  LoginView.m
//  myMusicApp
//
//  Created by mac on 2026/2/21.
//

#import "LoginView.h"

@implementation LoginView

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    CGFloat w = self.bounds.size.width;
        self.backgroundColor = UIColor.whiteColor;

        UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(0,120,w,40)];
        title.text = @"验证码登录";
        title.textAlignment = NSTextAlignmentCenter;
        title.font = [UIFont boldSystemFontOfSize:22];
        [self addSubview:title];

        self.phoneField = [[UITextField alloc] initWithFrame:CGRectMake(40,200,w-80,45)];
        self.phoneField.placeholder = @"请输入手机号";
        self.phoneField.borderStyle = UITextBorderStyleRoundedRect;
        self.phoneField.keyboardType = UIKeyboardTypeNumberPad;
        [self addSubview:self.phoneField];

        self.captchaField = [[UITextField alloc] initWithFrame:CGRectMake(40,260,w-160,45)];
        self.captchaField.placeholder = @"请输入验证码";
        self.captchaField.borderStyle = UITextBorderStyleRoundedRect;
        [self addSubview:self.captchaField];

        self.sendButton = [UIButton buttonWithType:UIButtonTypeSystem];
        self.sendButton.frame = CGRectMake(w-110,260,70,45);
        [self.sendButton setTitle:@"发送" forState:UIControlStateNormal];
        self.sendButton.backgroundColor = UIColor.grayColor;
        [self.sendButton setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        self.sendButton.layer.cornerRadius = 6;
        [self addSubview:self.sendButton];

        self.loginButton = [UIButton buttonWithType:UIButtonTypeSystem];
        self.loginButton.frame = CGRectMake(40,330,w-80,50);
        [self.loginButton setTitle:@"登录" forState:UIControlStateNormal];
        self.loginButton.backgroundColor = UIColor.redColor;
        [self.loginButton setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        self.loginButton.layer.cornerRadius = 8;
        [self addSubview:self.loginButton];
}

@end
