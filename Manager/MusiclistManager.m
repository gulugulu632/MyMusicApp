//
//  MusiclistManager.m
//  myMusicApp
//
//  Created by mac on 2026/1/9.
//

#import "MusiclistManager.h"

@implementation MusiclistManager

+ (instancetype)sharedManager {
    static MusiclistManager *manager;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        manager = [[MusiclistManager alloc] init];
        manager.playlist = [NSMutableArray array];
        manager.currentIndex = 0;
    });
    return manager;
}

- (TrackModel *)currentTrack {
    if (self.playlist.count == 0) return nil;
    if (self.currentIndex >= self.playlist.count) {
        self.currentIndex = 0;
    }
    return self.playlist[self.currentIndex];
}

- (TrackModel *)prevTrack {
    if (self.playlist.count == 0) return nil;
    
    self.currentIndex--;
    if (self.currentIndex < 0) {
        self.currentIndex = self.playlist.count - 1;
    }
    return self.playlist[self.currentIndex];
}

- (TrackModel *)nextTrack {
    if (self.playlist.count == 0) return nil;
    
    self.currentIndex++;
    if (self.currentIndex >= self.playlist.count) {
        self.currentIndex = 0;
    }
    return self.playlist[self.currentIndex];
}

- (void)playWithPlaylist:(NSArray<TrackModel *> *)list index:(NSInteger)index {
    if (list.count == 0) {
        return;
    }
    
    self.playlist = [list mutableCopy];
    self.currentIndex = index;
}

@end
