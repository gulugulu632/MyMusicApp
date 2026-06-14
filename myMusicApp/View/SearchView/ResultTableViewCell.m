//
//  ResultTableViewCell.m
//  myMusicApp
//
//  Created by mac on 2026/1/16.
//

#import "ResultTableViewCell.h"
#import <Masonry/Masonry.h>
#import <SDWebImage/SDWebImage.h>

@implementation ResultTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.backgroundColor = [UIColor clearColor];
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        [self setupUI];
        
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(pressCell)];
        [self addGestureRecognizer:tap];
    }
    return self;
}

- (void)setupUI {
    self.coverImageView = [[UIImageView alloc] init];
    self.coverImageView.contentMode = UIViewContentModeScaleAspectFill;
    [self.contentView addSubview:self.coverImageView];
    self.trackLabel = [[UILabel alloc] init];
    self.trackLabel.font = [UIFont boldSystemFontOfSize:16];
    self.trackLabel.textColor = [UIColor whiteColor];
    self.trackLabel.numberOfLines = 1;
    [self.contentView addSubview:self.trackLabel];
    self.artistLabel = [[UILabel alloc] init];
    self.artistLabel.font = [UIFont systemFontOfSize:14];
    self.artistLabel.textColor = [UIColor lightGrayColor];
    self.artistLabel.numberOfLines = 1;
    [self.contentView addSubview:self.artistLabel];
    
    [self.coverImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.contentView.mas_left).offset(5);
        make.top.equalTo(self.contentView.mas_top).offset(5);
        make.bottom.equalTo(self.contentView.mas_bottom).offset(-5);
        make.height.width.mas_equalTo(50);
    }];
    [self.trackLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.coverImageView.mas_right).offset(5);
        make.right.equalTo(self.contentView.mas_right).offset(-5);
        make.top.equalTo(self.contentView.mas_top).offset(10);
        make.height.mas_equalTo(19);
    }];
    [self.artistLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.coverImageView.mas_right).offset(5);
        make.right.equalTo(self.contentView.mas_right).offset(-5);
        make.bottom.equalTo(self.contentView.mas_bottom).offset(-10);
        make.height.mas_equalTo(16);
    }];
}

- (void)configureWithTrackModel:(TrackModel *)model {
    if (!model) {
        return;
    }
    self.trackLabel.text = @"未知歌曲";
    if (model.trackName) {
        self.trackLabel.text = model.trackName;
    }
    self.artistLabel.text = @"未知歌手";
    if (model.artist) {
        self.artistLabel.text = model.artist;
    }
    if (model.imageURL.length > 0) {
        [self.coverImageView sd_setImageWithURL:[NSURL URLWithString:model.imageURL]];
    } else {
        [self.coverImageView sd_cancelCurrentImageLoad];
        self.coverImageView.image = nil;
    }
}

- (void)pressCell {
    if (self.tapTableBlock) {
        self.tapTableBlock();
    }
}

@end
