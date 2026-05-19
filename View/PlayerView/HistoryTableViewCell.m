//
//  HistoryTableViewCell.m
//  myMusicApp
//
//  Created by mac on 2026/3/5.
//

#import "HistoryTableViewCell.h"
#import "TrackModel.h"
#import "PlayHistoryModel.h"
#import "CacheManager.h"
#import <Masonry/Masonry.h>
#import <SDWebImage/SDWebImage.h>

@interface HistoryTableViewCell ()

@property (nonatomic, strong) UIImageView *coverImageView;
@property (nonatomic, strong) UILabel *trackNameLabel;
@property (nonatomic, strong) UILabel *artistLabel;
@property (nonatomic, strong) UIButton *deleteButton;
@property (nonatomic, strong) TrackModel *track;

@end

@implementation HistoryTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.backgroundColor = [UIColor blackColor];
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    // 先创建所有UI元素
    self.cacheLabel = [[UILabel alloc] init];
    self.cacheLabel.textColor = [UIColor greenColor];
    self.cacheLabel.font = [UIFont systemFontOfSize:12];
    self.cacheLabel.text = @"已缓存";
    self.cacheLabel.hidden = YES;  // 默认隐藏
    [self.contentView addSubview:self.cacheLabel];
    
    self.coverImageView = [[UIImageView alloc] init];
    self.coverImageView.backgroundColor = [UIColor darkGrayColor];
    self.coverImageView.layer.cornerRadius = 4;
    self.coverImageView.layer.masksToBounds = YES;
    self.coverImageView.contentMode = UIViewContentModeScaleAspectFill;
    [self.contentView addSubview:self.coverImageView];
    
    self.trackNameLabel = [[UILabel alloc] init];
    self.trackNameLabel.textColor = [UIColor whiteColor];
    self.trackNameLabel.font = [UIFont systemFontOfSize:16];
    [self.contentView addSubview:self.trackNameLabel];
    
    self.artistLabel = [[UILabel alloc] init];
    self.artistLabel.textColor = [UIColor lightGrayColor];
    self.artistLabel.font = [UIFont systemFontOfSize:14];
    [self.contentView addSubview:self.artistLabel];
    
    self.deleteButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.deleteButton setImage:[UIImage imageNamed:@"delete_icon"] forState:UIControlStateNormal];
    [self.deleteButton addTarget:self action:@selector(deleteButtonTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.contentView addSubview:self.deleteButton];
    
    // 设置约束
    [self.cacheLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.deleteButton.mas_left).offset(-10);
        make.centerY.equalTo(self.contentView);
    }];
    
    [self.coverImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.contentView).offset(15);
        make.centerY.equalTo(self.contentView);
        make.width.height.mas_equalTo(50);
    }];
    
    [self.trackNameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.coverImageView.mas_right).offset(12);
        make.top.equalTo(self.coverImageView.mas_top).offset(4);
        make.right.equalTo(self.cacheLabel.mas_left).offset(-10);
    }];
    
    [self.artistLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.trackNameLabel);
        make.bottom.equalTo(self.coverImageView.mas_bottom).offset(-4);
        make.right.equalTo(self.cacheLabel.mas_left).offset(-10);
    }];
    
    [self.deleteButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.contentView).offset(-15);
        make.centerY.equalTo(self.contentView);
        make.width.height.mas_equalTo(30);
    }];
}

- (void)configureWithTrack:(TrackModel *)track {
    self.track = track;
    self.trackNameLabel.text = track.trackName ?: @"未知歌曲";
    self.artistLabel.text = track.artist ?: @"未知歌手";
    
    // 设置封面图
    if (track.imageURL && track.imageURL.length > 0) {
        [self.coverImageView sd_setImageWithURL:[NSURL URLWithString:track.imageURL]
                               placeholderImage:[UIImage imageNamed:@"default_cover"]];
    } else {
        self.coverImageView.image = [UIImage imageNamed:@"default_cover"];
    }
    
    // 检查缓存状态
    [self checkCacheStatus];
}

#pragma mark - 检查缓存状态
- (void)checkCacheStatus {
    if (!self.track || !self.track.trackID) {
        self.cacheLabel.hidden = YES;
        return;
    }
    
    // 使用CacheManager的isTrackCached:方法检查是否已缓存
    CacheManager *cacheManager = [CacheManager sharedManager];
    BOOL isCached = [cacheManager isTrackCached:self.track.trackID];
    
    if (isCached) {
        self.cacheLabel.hidden = NO;
        NSLog(@"歌曲已缓存: %@", self.track.trackName);
    } else {
        self.cacheLabel.hidden = YES;
    }
}

- (void)deleteButtonTapped {
    if (self.deleteBlock) {
        self.deleteBlock();
    }
}

@end
