//
//  PlaylistCollectionViewCell.m
//  myMusicApp
//
//  Created by mac on 2025/12/15.
//

#import "PlaylistCollectionViewCell.h"
#import <SDWebImage/SDWebImage.h>
#import <Masonry/Masonry.h>

@implementation PlaylistCollectionViewCell

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self setupUI];
        [self setupTapGesture];
    }
    return self;
}

- (void)setupUI {
    self.imageView = [[UIImageView alloc] init];
    [self.contentView addSubview:self.imageView];
    self.playlistLabel = [[UILabel alloc] init];
    self.playlistLabel.font = [UIFont systemFontOfSize:14];
    self.playlistLabel.textColor = [UIColor whiteColor];
    self.playlistLabel.numberOfLines = 2;
    [self.contentView addSubview:self.playlistLabel];
    
    [self.imageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top).offset(0);
        make.left.right.equalTo(self.contentView).offset(5);
        make.height.equalTo(self.imageView.mas_width);
    }];
    [self.playlistLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.imageView.mas_bottom).offset(5);
        make.left.right.equalTo(self.contentView);
    }];
}

- (void)configureWithModel:(PlaylistModel *)model {
    self.playlist = model;
    [self.imageView sd_setImageWithURL:[NSURL URLWithString:model.imageURL]];
    self.playlistLabel.text = model.playlistName;
}

- (void)setupTapGesture {
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(pressTap:)];
    [self addGestureRecognizer:tap];
    self.userInteractionEnabled = YES;
}

- (void)pressTap:(UITapGestureRecognizer *)gesture {
    if (self.tapCollectionViewBlock) {
        self.tapCollectionViewBlock(self.playlist);
    }
}

@end
