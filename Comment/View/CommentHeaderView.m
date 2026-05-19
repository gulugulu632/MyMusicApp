//
//  CommentHeaderView.m
//  myMusicApp
//
//  Created by mac on 2026/3/5.
//

#import "CommentHeaderView.h"
#import <Masonry/Masonry.h>

@implementation CommentHeaderView

- (instancetype)init {
    self = [super init];
    if (self) {
        self.backgroundColor = [UIColor blackColor];
        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    self.backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.backBtn setImage:[UIImage imageNamed:@"Back.png"] forState:UIControlStateNormal];
    [self.backBtn addTarget:self action:@selector(backTapped) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:self.backBtn];
    
    [self.backBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self).offset(15);
        make.bottom.equalTo(self).offset(-10);
        make.size.mas_equalTo(CGSizeMake(30, 30));
    }];
}

- (void)backTapped {
    if (self.pressBackBlock) {
        self.pressBackBlock();
    }
}

@end
