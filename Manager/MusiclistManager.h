//
//  MusiclistManager.h
//  myMusicApp
//
//  Created by mac on 2026/1/9.
//

#import <Foundation/Foundation.h>
#import "TrackModel.h"

@interface MusiclistManager : NSObject

@property (nonatomic, strong) NSMutableArray<TrackModel *> *playlist;
@property (nonatomic, assign) NSInteger currentIndex;

+ (instancetype)sharedManager;
- (TrackModel *)currentTrack;
- (TrackModel *)prevTrack;
- (TrackModel *)nextTrack;
- (void)playWithPlaylist:(NSArray<TrackModel *> *)list index:(NSInteger)index;

@end
