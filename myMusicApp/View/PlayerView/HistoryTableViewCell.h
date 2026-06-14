//
//  HistoryTableViewCell.h
//  myMusicApp
//
//  Created by mac on 2026/3/5.
//

#import <UIKit/UIKit.h>
#import "TrackModel.h"
#import "PlayHistoryModel.h"

@interface HistoryTableViewCell : UITableViewCell

@property (nonatomic, strong) UILabel *cacheLabel;

@property (nonatomic, copy) void (^deleteBlock)(void);

- (void)configureWithTrack:(TrackModel *)track;

@end
