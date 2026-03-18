//
//  ArtistCollectionViewCell.m
//  myMusicApp
//
//  Created by mac on 2025/12/12.
//

#import "ArtistCollectionViewCell.h"
#import <SDWebImage/SDWebImage.h>
#import <Masonry/Masonry.h>

@implementation ArtistCollectionViewCell

-(instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self setupUI];
        [self setupTapGesture];
    }
    return self;
}

- (void)setupUI {
    self.imageView = [[UIImageView alloc] init];
    self.imageView.clipsToBounds = YES;
    self.imageView.layer.cornerRadius = 75;
    self.imageView.layer.masksToBounds = YES;
    [self.contentView addSubview:self.imageView];
    self.artistLabel = [[UILabel alloc] init];
    self.artistLabel.font = [UIFont systemFontOfSize:12];
    self.artistLabel.textColor = [UIColor whiteColor];
    self.artistLabel.numberOfLines = 2;
    [self.contentView addSubview:self.artistLabel];
    
    [self.imageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top).offset(0);
        make.left.right.equalTo(self.contentView).offset(5);
        make.height.equalTo(self.imageView.mas_width);
    }];
    [self.artistLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.imageView.mas_bottom).offset(20);
        make.centerX.equalTo(self.imageView.mas_centerX);
    }];
}

- (void)configureWithModel:(ArtistModel *)model {
    self.artist = model;
    [self.imageView sd_setImageWithURL:[NSURL URLWithString:model.imageURL]];
    self.artistLabel.text = model.artistName;
}

- (void)setupTapGesture {
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(pressTap:)];
    [self addGestureRecognizer:tap];
    self.userInteractionEnabled = YES;
}

- (void)pressTap:(UITapGestureRecognizer *)gesture {
    if (self.tapCollectionViewBlock) {
        self.tapCollectionViewBlock(self.artist);
    }
}

@end
