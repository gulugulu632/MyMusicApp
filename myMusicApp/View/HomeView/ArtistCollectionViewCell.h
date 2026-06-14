//
//  ArtistCollectionViewCell.h
//  myMusicApp
//
//  Created by mac on 2025/12/12.
//

#import <UIKit/UIKit.h>
#import "ArtistModel.h"

typedef void(^ArtistCellTapBlock)(ArtistModel *artist);

@interface ArtistCollectionViewCell : UICollectionViewCell

@property (nonatomic, strong) UIImageView *imageView;
@property (nonatomic, strong) UILabel *artistLabel;
@property (nonatomic, strong) ArtistModel *artist;

@property (nonatomic, copy) ArtistCellTapBlock tapCollectionViewBlock;

- (void)configureWithModel:(ArtistModel *)model;

@end
