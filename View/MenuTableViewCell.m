//
//  MenuTableViewCell.m
//  myMusicApp
//
//  Created by mac on 2026/3/4.
//

#import "MenuTableViewCell.h"
#import <Masonry/Masonry.h>

@implementation MenuTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self setupUI];
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.backgroundColor = [UIColor clearColor];
    }
    return self;
}

- (void)setupUI {
    self.contentView.backgroundColor = [UIColor colorWithRed:0.15 green:0.15 blue:0.15 alpha:1.0];
    self.contentView.layer.cornerRadius = 15;
    
    self.titleLabel = [[UILabel alloc] init];
    self.titleLabel.font = [UIFont systemFontOfSize:16];
    self.titleLabel.textColor = [UIColor whiteColor];
    [self.contentView addSubview:self.titleLabel];
    
    self.countLabel = [[UILabel alloc] init];
    self.countLabel.font = [UIFont systemFontOfSize:14];
    self.countLabel.textColor = [UIColor lightGrayColor];
    self.countLabel.textAlignment = NSTextAlignmentRight;
    [self.contentView addSubview:self.countLabel];
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.contentView.mas_left).offset(10);
        make.centerY.equalTo(self.contentView);
    }];
    
    [self.countLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.contentView.mas_right).offset(-10);
        make.centerY.equalTo(self.contentView);
        make.left.greaterThanOrEqualTo(self.titleLabel.mas_right).offset(10);
    }];
}

- (void)configureWithTitle:(NSString *)title count:(NSInteger)count {
    self.titleLabel.text = title;
    
    NSString *unit = @"首";
    if ([title isEqualToString:@"我的歌单"]) {
        unit = @"个";
    }
    self.countLabel.text = [NSString stringWithFormat:@"%ld %@", (long)count, unit];
}

@end
