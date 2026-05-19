//
//  PlaylistCollectionViewCell.h
//  myMusicApp
//
//  Created by mac on 2025/12/15.
//

#import <UIKit/UIKit.h>
#import "PlaylistModel.h"

typedef void(^PlaylistCellTapBlock)(PlaylistModel *playlist);

@interface PlaylistCollectionViewCell : UICollectionViewCell

@property (nonatomic, strong) UIImageView *imageView;
@property (nonatomic, strong) UILabel *playlistLabel;
@property (nonatomic, strong) PlaylistModel *playlist;

@property (nonatomic, copy) PlaylistCellTapBlock tapCollectionViewBlock;

- (void)configureWithModel:(PlaylistModel *)model;

@end
