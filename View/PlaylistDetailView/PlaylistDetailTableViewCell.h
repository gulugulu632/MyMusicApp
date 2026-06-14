//
//  PlaylistDetailTableViewCell.h
//  myMusicApp
//
//  Created by mac on 2025/12/15.
//

#import <UIKit/UIKit.h>
#import "TrackModel.h"
#import "PlaylistModel.h"

@class PlaylistDetailTableViewCell;

typedef void(^TrackTapBlock)(TrackModel *model);
typedef void(^ReturnBtnTapBlock)(PlaylistDetailTableViewCell *tableViewCell);

@interface PlaylistDetailTableViewCell : UITableViewCell<UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout>

@property (nonatomic, strong) UICollectionView *collectionView;
@property (nonatomic, strong) NSArray<TrackModel *> *tracks;
@property (nonatomic, strong) UIImageView *PlaylistImageView;
@property (nonatomic, strong) UILabel *descriptionLabel;
@property (nonatomic, strong) UIButton *returnBtn;
@property (nonatomic, strong) UIButton *favoriteButton;

@property (nonatomic, copy) TrackTapBlock tapTrackTableViewBlock;
@property (nonatomic, copy) ReturnBtnTapBlock tapReturnBtnBlock;
@property (nonatomic, copy) void (^tapFavoriteButtonBlock)(PlaylistDetailTableViewCell *tableViewCell);

- (void)configureWithTracks:(NSArray<TrackModel *> *)tracks;
- (void)configureWithPlaylistModel:(PlaylistModel *)model;

@end
