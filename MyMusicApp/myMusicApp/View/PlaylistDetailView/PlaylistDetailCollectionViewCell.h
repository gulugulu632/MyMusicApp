//
//  PlaylistDetailCollectionViewCell.h
//  myMusicApp
//
//  Created by mac on 2025/12/15.
//

#import <UIKit/UIKit.h>
#import "TrackModel.h"

typedef void(^TrackCellTapBlock)(TrackModel *model);

@interface PlaylistDetailCollectionViewCell : UICollectionViewCell

@property (nonatomic, strong) UIImageView *imageView;
@property (nonatomic, strong) UILabel *trackLabel;
@property (nonatomic, strong) UILabel *artistLabel;
@property (nonatomic, strong) UIButton *moreBtn;

@property (nonatomic, strong) TrackModel *trackModel;
@property (nonatomic, copy) TrackCellTapBlock tapTrackCollectionViewBlock;

- (void)configureWithTrackModel:(TrackModel *)model;

@end
