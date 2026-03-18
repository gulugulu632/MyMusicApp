//
//  CommentManager.h
//  myMusicApp
//
//  Created by mac on 2026/3/4.
//

#import <Foundation/Foundation.h>
#import "TrackModel.h"
#import "CommentModel.h"

@interface CommentManager : NSObject

+ (instancetype)sharedManager;
- (void)fetchCommentsWithTrack:(TrackModel *)track offset:(NSInteger)offset limit:(NSInteger)limit completion:(void (^)(NSArray<CommentModel *> * _Nullable comments, NSError * _Nullable error))completion;

@end
