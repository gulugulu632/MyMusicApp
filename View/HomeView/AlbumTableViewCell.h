//
//  AlbumTableViewCell.h
//  myMusicApp
//
//  Created by mac on 2025/12/11.
//

#import <UIKit/UIKit.h>
#import "AlbumModel.h"

typedef void(^AlbumTapBlock)(AlbumModel *album);

@interface AlbumTableViewCell : UITableViewCell<UICollectionViewDelegate, UICollectionViewDataSource>

@property (nonatomic, strong) UICollectionView *collectionView;
@property (nonatomic, strong) NSArray<AlbumModel*> *albums;
@property (nonatomic, strong) UILabel *sectionLabel;

@property (nonatomic, copy) AlbumTapBlock tapTableViewBlock;

- (void)configureWithAlbums:(NSArray<AlbumModel*> *)albums;

@end
