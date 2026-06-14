//
//  LikeManager.h
//  myMusicApp
//
//  Created by mac on 2026/3/3.
//

#import <Foundation/Foundation.h>
#import "TrackModel.h"

@interface LikeManager : NSObject

@property (nonatomic, strong, readonly) NSMutableArray<TrackModel *> *likedTracks;

+ (instancetype)sharedManager;

- (BOOL)isTrackLiked:(NSString *)trackID;
- (void)addToLiked:(TrackModel *)track;
- (void)removeFromLiked:(TrackModel *)track;
- (NSArray<TrackModel *> *)getAllLikedTracks;
- (NSInteger)getTotalCount;
- (void)clearAllLiked;

@end
