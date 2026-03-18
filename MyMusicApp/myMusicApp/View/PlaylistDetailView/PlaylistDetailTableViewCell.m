//
//  PlaylistDetailTableViewCell.m
//  myMusicApp
//
//  Created by mac on 2025/12/15.
//

#import "PlaylistDetailTableViewCell.h"
#import "PlaylistDetailCollectionViewCell.h"
#import "MusiclistManager.h"
#import "PlayerManager.h"
#import <SDWebImage/SDWebImage.h>
#import <Masonry/Masonry.h>

@implementation PlaylistDetailTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self setupView];
        [self setupCollectionView];
        self.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    return self;
}

-(void) setupView {
    self.PlaylistImageView = [[UIImageView alloc] init];
    [self.contentView addSubview:self.PlaylistImageView];
    self.descriptionLabel = [[UILabel alloc] init];
    self.descriptionLabel.font = [UIFont boldSystemFontOfSize:14];
    self.descriptionLabel.textColor = [UIColor whiteColor];
    self.descriptionLabel.numberOfLines = 0;
    [self.contentView addSubview:self.descriptionLabel];
    
    self.returnBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.returnBtn setImage:[[UIImage imageNamed:@"Return.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
    [self.contentView addSubview:self.returnBtn];
    
    self.favoriteButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.favoriteButton setImage:[UIImage imageNamed:@"UnLike"] forState:UIControlStateNormal];
    [self.favoriteButton setImage:[UIImage imageNamed:@"Like"] forState:UIControlStateSelected];
    [self.favoriteButton addTarget:self action:@selector(pressFavorite) forControlEvents:UIControlEventTouchUpInside];
    [self.contentView addSubview:self.favoriteButton];
    
    [self.PlaylistImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top).offset(5);
        make.centerX.equalTo(self.contentView.mas_centerX);
        make.height.width.mas_equalTo(200);
    }];
    [self.descriptionLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.PlaylistImageView.mas_bottom).offset(10);
        make.left.equalTo(self.contentView.mas_left).offset(10);
        make.right.equalTo(self.contentView.mas_right).offset(-10);
    }];
    [self.returnBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top).offset(5);
        make.left.equalTo(self.contentView.mas_left).offset(10);
        make.width.height.mas_equalTo(40);
    }];
    [self.returnBtn addTarget:self action:@selector(pressReturn) forControlEvents:UIControlEventTouchUpInside];
    
    [self.favoriteButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.returnBtn);
        make.right.equalTo(self.contentView.mas_right).offset(-10);
        make.width.height.mas_equalTo(32);
    }];
}

- (void)pressReturn {
    if (self.tapReturnBtnBlock) {
        self.tapReturnBtnBlock(self);
    }
}

- (void)pressFavorite {
    if (self.tapFavoriteButtonBlock) {
        self.tapFavoriteButtonBlock(self);
    }
}

- (void) setupCollectionView {
    CGFloat screenWidth = [UIScreen mainScreen].bounds.size.width;
    
    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
    layout.scrollDirection = UICollectionViewScrollDirectionVertical;
    layout.minimumInteritemSpacing = 0;
    layout.minimumLineSpacing = 0;
    layout.itemSize = CGSizeMake(screenWidth, 80);
    layout.sectionInset = UIEdgeInsetsMake(0, 0, 0, 0);
    
    self.collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
    self.collectionView.scrollEnabled = NO;
    self.collectionView.delegate = self;
    self.collectionView.dataSource = self;
    [self.collectionView registerClass:[PlaylistDetailCollectionViewCell class] forCellWithReuseIdentifier:@"trackCell"];
    self.collectionView.backgroundColor = [UIColor blackColor];
    [self.contentView addSubview:self.collectionView];
    
    [self.collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.descriptionLabel.mas_bottom).offset(10);
        make.bottom.equalTo(self.contentView.mas_bottom).offset(-10);
        make.left.equalTo(self.contentView.mas_left);
        make.right.equalTo(self.contentView.mas_right);
    }];
}

- (void)configureWithTracks:(NSArray<TrackModel*> *)tracks {
    self.tracks = tracks;
    if (tracks.count == 0) {
        self.collectionView.hidden = YES;
    } else {
        self.collectionView.hidden = NO;
        [self.collectionView reloadData];
    }
}

- (void)configureWithPlaylistModel:(PlaylistModel *)model {
    NSString *imageURL = nil;
    if ([model.imageURL isKindOfClass:[NSString class]]) {
        imageURL = model.imageURL;
    }
    if (imageURL.length > 0) {
        [self.PlaylistImageView sd_setImageWithURL:[NSURL URLWithString:imageURL]];
    } else {
        [self.PlaylistImageView setImage:[UIImage imageNamed:@"nil.png"]];
    }
    if ([model.playlistDescription isEqual:[NSNull null]] || model.playlistDescription.length == 0) {
        self.descriptionLabel.text = @"暂无歌单介绍";
    } else {
        self.descriptionLabel.text = model.playlistDescription;
    }
}

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.tracks.count;
}

- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    PlaylistDetailCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"trackCell" forIndexPath:indexPath];
    cell.backgroundColor = [UIColor blackColor];
    TrackModel *model = self.tracks[indexPath.item];
    [cell configureWithTrackModel:model];
    
    __weak typeof(self) weakSelf = self;
    cell.tapTrackCollectionViewBlock = ^(TrackModel *model) {
        NSInteger index = [weakSelf.tracks indexOfObject:model];
        MusiclistManager *manager = [MusiclistManager sharedManager];
        [manager playWithPlaylist:weakSelf.tracks index:index];
        [[PlayerManager sharedManager] play];
        if (weakSelf.tapTrackTableViewBlock) {
            weakSelf.tapTrackTableViewBlock(model);
        }
    };
    
    return cell;
}

@end
