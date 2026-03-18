//
//  PlaylistDetailCollectionViewCell.m
//  myMusicApp
//
//  Created by mac on 2025/12/15.
//

#import "PlaylistDetailCollectionViewCell.h"
#import <SDWebImage/SDWebImage.h>
#import <Masonry/Masonry.h>

@implementation PlaylistDetailCollectionViewCell

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self setupUI];
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(pressTap:)];
        [self.contentView addGestureRecognizer:tap];
    }
    return self;
}

- (void)setupUI {
    self.imageView = [[UIImageView alloc] init];
    [self.contentView addSubview:self.imageView];
    self.trackLabel = [[UILabel alloc] init];
    self.trackLabel.font = [UIFont systemFontOfSize:16];
    self.trackLabel.textColor = [UIColor whiteColor];
    self.trackLabel.numberOfLines = 1;
    [self.contentView addSubview:self.trackLabel];
    self.artistLabel = [[UILabel alloc] init];
    self.artistLabel.font = [UIFont systemFontOfSize:14];
    self.artistLabel.textColor = [UIColor lightGrayColor];
    self.artistLabel.numberOfLines = 1;
    [self.contentView addSubview:self.artistLabel];
    self.moreBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.moreBtn setImage:[[UIImage imageNamed:@"More.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
    [self.moreBtn addTarget:self action:@selector(pressMoreBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.contentView addSubview:self.moreBtn];
    
    [self.imageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.contentView).offset(10);
        make.centerY.equalTo(self.contentView);
        make.width.height.mas_equalTo(60);
    }];
    [self.trackLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.imageView.mas_top).offset(5);
        make.left.equalTo(self.imageView.mas_right).offset(10);
        make.right.equalTo(self.contentView).offset(-10);
        //make.width.mas_equalTo(200);
    }];
    [self.artistLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.imageView.mas_bottom).offset(-5);
        make.left.equalTo(self.imageView.mas_right).offset(10);
        make.right.equalTo(self.contentView).offset(-10);
    }];
    [self.moreBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.contentView).offset(-10);
        make.centerY.equalTo(self.contentView);
    }];
}

- (void)configureWithTrackModel:(TrackModel *)model {
    NSString *imgUrl = model.imageURL;
    if (imgUrl && ![imgUrl isEqual:[NSNull null]] && [imgUrl isKindOfClass:[NSString class]] && imgUrl.length>0) {
        [self.imageView sd_setImageWithURL:[NSURL URLWithString:imgUrl]];
    } else {
        [self.imageView setImage:[UIImage imageNamed:@"nil.png"]];
    }
    self.trackLabel.text = model.trackName;
    self.artistLabel.text = model.artist;
    self.trackModel = model;
}

- (void)pressTap:(UITapGestureRecognizer *)gesture {
    NSLog(@"点击了collectionview");
    if (self.tapTrackCollectionViewBlock && self.trackModel) {
        self.tapTrackCollectionViewBlock(self.trackModel);
    }
}

- (void)pressMoreBtn {
    
}

@end
