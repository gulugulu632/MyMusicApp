//
//  PersonalView.m
//  myMusicApp
//
//  Created by mac on 2026/1/23.
//

#import "PersonalView.h"
#import <Masonry/Masonry.h>

@implementation PersonalView

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    self.backgroundColor = [UIColor colorWithRed:0.15 green:0.15 blue:0.15 alpha:1.0];
    self.layer.cornerRadius = 15;
    
    self.avatarButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.avatarButton.layer.cornerRadius = 35;
    self.avatarButton.clipsToBounds = YES;
    self.avatarButton.backgroundColor = [UIColor darkGrayColor];
    [self.avatarButton setImage:[UIImage imageNamed:@"default_avatar"] forState:UIControlStateNormal];
    [self addSubview:self.avatarButton];

    self.nameLabel = [[UILabel alloc] init];
    self.nameLabel.text = @"未登录";
    self.nameLabel.font = [UIFont boldSystemFontOfSize:18];
    self.nameLabel.textColor = [UIColor whiteColor];
    [self addSubview:self.nameLabel];

    self.loginTipLabel = [[UILabel alloc] init];
    self.loginTipLabel.text = @"点击头像登录";
    self.loginTipLabel.font = [UIFont systemFontOfSize:14];
    self.loginTipLabel.textColor = [UIColor lightGrayColor];
    [self addSubview:self.loginTipLabel];
    
    [self.avatarButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self).offset(20);
        make.centerY.equalTo(self);
        make.size.mas_equalTo(CGSizeMake(70, 70));
    }];
    
    [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.avatarButton.mas_right).offset(15);
        make.top.equalTo(self.avatarButton).offset(5);
        make.right.equalTo(self).offset(-20);
    }];
    
    [self.loginTipLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nameLabel);
        make.bottom.equalTo(self.avatarButton).offset(-5);
        make.right.equalTo(self).offset(-20);
    }];
}

@end
