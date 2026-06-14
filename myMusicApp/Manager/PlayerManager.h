//
//  PlayerManager.h
//  myMusicApp
//
//  Created by mac on 2025/12/15.
//
#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#import "TrackModel.h"

@interface PlayerManager : NSObject

@property (nonatomic, strong) AVPlayer *player;
@property (nonatomic, assign) BOOL isPlaying;
@property (nonatomic, strong) id timeObserver;
@property (nonatomic, strong) TrackModel *currentTrack;

+ (instancetype)sharedManager;
- (void)playTrack:(TrackModel *)track;
- (void)play;
- (void)pause;
- (void)prev;
- (void)next;
- (void)addTimeObserver:(void(^)(NSTimeInterval current, NSTimeInterval total))block;
- (void)seekTo:(CGFloat)progress;

@end
