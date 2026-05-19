//
//  RecommendCollectionViewCell.m
//  myMusicApp
//
//  Created by mac on 2026/1/16.
//

#import "RecommendCollectionViewCell.h"
#import <Masonry/Masonry.h>
#import <SDWebImage/SDWebImage.h>

@implementation RecommendCollectionViewCell

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self setupUI];
        //[self setupTapGesture];
    }
    return self;
}

- (void)setupUI {
    self.contentView.layer.cornerRadius = 10;
    self.contentView.layer.masksToBounds = YES;
    
    self.imageView = [[UIImageView alloc] init];
    [self.contentView addSubview:self.imageView];
    self.titleLabel = [[UILabel alloc] init];
    self.titleLabel.font = [UIFont boldSystemFontOfSize:20];
    self.titleLabel.textColor = [UIColor whiteColor];
    self.titleLabel.numberOfLines = 1;
    [self.contentView addSubview:self.titleLabel];
    self.descriptionLabel = [[UILabel alloc] init];
    self.descriptionLabel.font = [UIFont systemFontOfSize:14];
    self.descriptionLabel.textColor = [UIColor lightGrayColor];
    self.descriptionLabel.numberOfLines = 1;
    [self.contentView addSubview:self.descriptionLabel];
    
    [self.imageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.contentView);
    }];
    [self.descriptionLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.contentView.mas_bottom).offset(-5);
        make.left.equalTo(self.contentView).offset(5);
        make.right.equalTo(self.contentView).offset(-5);
        make.height.mas_equalTo(20);
    }];
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.descriptionLabel.mas_top).offset(-5);
        make.left.equalTo(self.contentView).offset(5);
        make.right.equalTo(self.contentView).offset(-5);
        make.height.mas_equalTo(20);
    }];
}

- (void)configureWithModel:(PlaylistModel *)model {
    PlaylistModel *playlistModel = (PlaylistModel *)model;
    self.playlist = playlistModel;
    if ([model.imageURL isKindOfClass:[NSString class]]) {
        [self.imageView sd_setImageWithURL:[NSURL URLWithString:model.imageURL]];
    }
    self.titleLabel.text = model.playlistName;
    self.descriptionLabel.text = model.playlistDescription;
}

@end
