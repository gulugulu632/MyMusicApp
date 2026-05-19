//
//  PlaylistTableViewCell.h
//  myMusicApp
//
//  Created by mac on 2025/12/15.
//

#import <UIKit/UIKit.h>
#import "PlaylistModel.h"

typedef void(^PlaylistTapBlock)(PlaylistModel *playlist);

@interface PlaylistTableViewCell : UITableViewCell<UICollectionViewDelegate, UICollectionViewDataSource>

@property (nonatomic, strong) UICollectionView *collectionView;
@property (nonatomic, strong) NSArray<PlaylistModel*> *playlists;
@property (nonatomic, strong) UILabel *sectionLabel;

@property (nonatomic, copy) PlaylistTapBlock tapTableViewBlock;

- (void)configureWithPlaylists:(NSArray<PlaylistModel*> *)playlists;

@end
