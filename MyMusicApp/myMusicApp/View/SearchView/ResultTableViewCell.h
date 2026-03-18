//
//  ResultTableViewCell.h
//  myMusicApp
//
//  Created by mac on 2026/1/16.
//

#import <UIKit/UIKit.h>
#import "TrackModel.h"

typedef void(^ResultTableCellTapBlock)(void);

@interface ResultTableViewCell : UITableViewCell <UICollectionViewDelegate, UICollectionViewDataSource>

@property (nonatomic, strong) UIImageView *coverImageView;
@property (nonatomic, strong) UILabel *trackLabel;
@property (nonatomic, strong) UILabel *artistLabel;

@property (nonatomic, copy) ResultTableCellTapBlock tapTableBlock;

- (void)configureWithTrackModel:(TrackModel *)model;

@end
