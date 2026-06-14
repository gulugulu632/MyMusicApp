//
//  PreloadManager.h
//  myMusicApp
//
//  Created by mac on 2026/3/5.
//

#import <Foundation/Foundation.h>
@class TrackModel;

@interface PreloadManager : NSObject

+ (instancetype)shared;
- (void)preloadNextTrack:(TrackModel *)track;
- (void)preloadTrackAtIndex:(NSInteger)index inPlaylist:(NSArray<TrackModel *> *)playlist;
- (void)clearAllPreloads;

@end
