//
//  AlbumCollectionViewCell.m
//  myMusicApp
//
//  Created by mac on 2025/12/11.
//

#import "AlbumCollectionViewCell.h"
#import <SDWebImage/SDWebImage.h>
#import <Masonry/Masonry.h>

@implementation AlbumCollectionViewCell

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
    self.albumLabel = [[UILabel alloc] init];
    self.albumLabel.font = [UIFont systemFontOfSize:14];
    self.albumLabel.textColor = [UIColor whiteColor];
    self.albumLabel.numberOfLines = 2;
    [self.contentView addSubview:self.albumLabel];
    self.artistLabel = [[UILabel alloc] init];
    self.artistLabel.font = [UIFont systemFontOfSize:12];
    self.artistLabel.textColor = [UIColor lightGrayColor];
    self.artistLabel.numberOfLines = 2;
    [self.contentView addSubview:self.artistLabel];
    
    [self.imageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top).offset(0);
        make.left.right.equalTo(self.contentView).offset(5);
        make.height.equalTo(self.imageView.mas_width);
    }];
    [self.albumLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.imageView.mas_bottom).offset(5);
        make.left.right.equalTo(self.contentView);
    }];
    [self.artistLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.albumLabel.mas_bottom).offset(5);
        make.left.right.equalTo(self.contentView);
    }];
}

- (void)configureWithModel:(AlbumModel *)model {
    self.album = model;
    [self.imageView sd_setImageWithURL:[NSURL URLWithString:model.imageURL]];
    self.albumLabel.text = model.albumName;
    self.artistLabel.text = model.artistName;
}

- (void)setupTapGesture {
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(pressTap:)];
    [self addGestureRecognizer:tap];
    self.userInteractionEnabled = YES;
}

- (void)pressTap:(UITapGestureRecognizer *)gesture {
    if (self.tapCollectionViewBlock) {
        self.tapCollectionViewBlock(self.album);
    }
}

@end
