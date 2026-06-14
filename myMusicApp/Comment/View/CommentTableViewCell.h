//
//  CommentTableViewCell.h
//  myMusicApp
//
//  Created by mac on 2026/3/4.
//

#import <UIKit/UIKit.h>
#import "CommentModel.h"

typedef void(^LikeTapBlock)(void);

@interface CommentTableViewCell : UITableViewCell

@property (nonatomic, copy) void (^likeButtonTappedBlock)(void);
@property (nonatomic, copy) void (^openCloseBlock)(void);

- (void)configureWithModel:(CommentModel *)model;

@end
