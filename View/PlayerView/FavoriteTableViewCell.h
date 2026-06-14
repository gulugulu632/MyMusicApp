//
//  FavoriteTableViewCell.h
//  myMusicApp
//
//  Created by mac on 2026/3/4.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class TrackModel;

@interface FavoriteTableViewCell : UITableViewCell

@property (nonatomic, copy) void (^unlikeBlock)(void);

- (void)configureWithTrack:(TrackModel *)track;

@end

NS_ASSUME_NONNULL_END
