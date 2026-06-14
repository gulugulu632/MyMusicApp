//
//  AlbumCollectionViewCell.h
//  myMusicApp
//
//  Created by mac on 2025/12/11.
//

#import <UIKit/UIKit.h>
#include "AlbumModel.h"

typedef void(^AlbumCellTapBlock)(AlbumModel *album);

@interface AlbumCollectionViewCell : UICollectionViewCell

@property (nonatomic, strong) UIImageView *imageView;
@property (nonatomic, strong) UILabel *albumLabel;
@property (nonatomic, strong) UILabel *artistLabel;
@property (nonatomic, strong) AlbumModel *album;

@property (nonatomic, copy) AlbumCellTapBlock tapCollectionViewBlock;

- (void)configureWithModel:(AlbumModel *)model;

@end
