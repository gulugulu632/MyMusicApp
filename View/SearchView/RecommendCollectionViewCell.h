//
//  RecommendCollectionViewCell.h
//  myMusicApp
//
//  Created by mac on 2026/1/16.
//

#import <UIKit/UIKit.h>
#import "PlaylistModel.h"

@interface RecommendCollectionViewCell : UICollectionViewCell

@property (nonatomic, strong) UIImageView *imageView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *descriptionLabel;
@property (nonatomic, strong) PlaylistModel *playlist;

- (void)configureWithModel:(PlaylistModel *)model;

@end
