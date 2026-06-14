//
//  PlayerManager.m
//  myMusicApp
//
//  Created by mac on 2025/12/15.
//
#import "PlayerManager.h"
#import "MusiclistManager.h"
#import "CacheManager.h"
#import "PlayHistoryModel.h"
#import "MusicResourceLoaderDelegate.h"

@interface PlayerManager ()

@property (nonatomic, assign) BOOL isSeeking;
@property (nonatomic, strong) MusicResourceLoaderDelegate *resourceLoaderDelegate;
@property (nonatomic, strong) dispatch_queue_t resourceLoaderQueue;

@end

@implementation PlayerManager

+ (instancetype)sharedManager {
    static PlayerManager *manager;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        manager = [[PlayerManager alloc] init];
        AVAudioSession *session = [AVAudioSession sharedInstance];
        [session setCategory:AVAudioSessionCategoryPlayback error:nil];
        [session setActive:YES error:nil];
    });
    return manager;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _resourceLoaderQueue = dispatch_queue_create("com.musicplayer.resourceloader", DISPATCH_QUEUE_SERIAL);
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(handlePlayToEnd) name:AVPlayerItemDidPlayToEndTimeNotification object:nil];
        [self.player addObserver:self forKeyPath:@"rate" options:NSKeyValueObservingOptionNew context:nil];
    }
    return self;
}

- (AVPlayer *)player {
    if (!_player) {
        _player = [[AVPlayer alloc] init];
    }
    return _player;
}

- (void)playTrack:(TrackModel *)track {
    if (!track) {
        return;
    }

    BOOL isSameTrack = NO;
    // 有歌曲ID的情况
    if (self.currentTrack.trackID.length > 0 && track.trackID.length > 0) {
        if ([self.currentTrack.trackID isEqualToString:track.trackID]) {
            isSameTrack = YES;
        } else {
            isSameTrack = NO;
        }
        // 没歌曲ID的情况
    } else {
        if (self.currentTrack == track) {
            isSameTrack = YES;
        } else {
            isSameTrack = NO;
        }
    }

    if (isSameTrack && self.player.currentItem) {
        if (self.isPlaying) {
            [self pause];
        } else {
            [self play];
        }
        return;
    }

    NSString *cachedPath = [[CacheManager sharedManager] getCachedPathForTrackID:track.trackID];
    NSString *urlString = cachedPath.length > 0 ? cachedPath : track.playURL;
    if ([urlString hasPrefix:@"http://"]) {
        urlString = [urlString stringByReplacingOccurrencesOfString:@"http://" withString:@"https://"];
    }

    NSURL *playURL = [self playableURLFromString:urlString];
    if (!playURL) {
        return;
    }

    self.currentTrack = track;

    MusiclistManager *manager = [MusiclistManager sharedManager];
    NSInteger index = [manager.playlist indexOfObject:track];
    if (index != NSNotFound) {
        manager.currentIndex = index;
    }

    [self.resourceLoaderDelegate cancelLoading];
    self.resourceLoaderDelegate = nil;

    if ([self isRemoteURL:playURL]) {
        MusicResourceLoaderDelegate *loader = [[MusicResourceLoaderDelegate alloc] initWithTrackID:track.trackID originalURL:playURL];
        self.resourceLoaderDelegate = loader;

        __weak typeof(self) weakSelf = self;
        [loader prepareWithCompletion:^(BOOL success, BOOL rangeSupported) {
            __strong typeof(weakSelf) strongSelf = weakSelf;
            if (!strongSelf || ![strongSelf isTrack:track sameAsTrack:strongSelf.currentTrack]) {
                return;
            }

            AVPlayerItem *item = nil;
            if (success && rangeSupported) {
                NSURL *streamURL = [MusicResourceLoaderDelegate streamingURLWithTrackID:track.trackID originalURL:playURL];
                AVURLAsset *asset = [AVURLAsset URLAssetWithURL:streamURL options:nil];
                [asset.resourceLoader setDelegate:loader queue:strongSelf.resourceLoaderQueue];
                item = [AVPlayerItem playerItemWithAsset:asset];
            } else {
                [loader cancelLoading];
                strongSelf.resourceLoaderDelegate = nil;
                item = [AVPlayerItem playerItemWithURL:playURL];
            }
            [strongSelf replaceCurrentItem:item withTrack:track];
        }];
        return;
    }

    AVPlayerItem *item = [AVPlayerItem playerItemWithURL:playURL];
    [self replaceCurrentItem:item withTrack:track];
}

- (void)play {
    [self.player play];
    self.isPlaying = YES;
    [[NSNotificationCenter defaultCenter] postNotificationName:@"PlayerStateChanged" object:nil];
}

- (void)pause {
    [self.player pause];
    self.isPlaying = NO;
    [[NSNotificationCenter defaultCenter] postNotificationName:@"PlayerStateChanged" object:nil];
}

- (void)prev {
    MusiclistManager *manager = [MusiclistManager sharedManager];
    if (manager.playlist.count == 0) return;

    TrackModel *prev = [manager prevTrack];
    if (prev) {
        [self playTrack:prev];
    } else {
        manager.currentIndex = manager.playlist.count - 1;
        [self playTrack:manager.playlist.lastObject];
    }
}

- (void)next {
    MusiclistManager *manager = [MusiclistManager sharedManager];
    if (manager.playlist.count == 0) return;

    TrackModel *next = [manager nextTrack];
    if (next) {
        [self playTrack:next];
    } else {
        manager.currentIndex = 0;
        [self playTrack:manager.playlist.firstObject];
    }
}

- (void)handlePlayToEnd {
    [self next];
}

// 统一处理播放地址，防止播放器崩溃
- (NSURL *)playableURLFromString:(NSString *)urlString {
    if (urlString.length == 0) {
        return nil;
    }
    if ([[NSFileManager defaultManager] fileExistsAtPath:urlString]) {
        return [NSURL fileURLWithPath:urlString];
    }
    return [NSURL URLWithString:urlString];
}

- (BOOL)isRemoteURL:(NSURL *)url {
    NSString *scheme = url.scheme.lowercaseString;
    return [scheme isEqualToString:@"http"] || [scheme isEqualToString:@"https"];
}

- (BOOL)isTrack:(TrackModel *)track sameAsTrack:(TrackModel *)otherTrack {
    if (track.trackID.length > 0 && otherTrack.trackID.length > 0) {
        return [track.trackID isEqualToString:otherTrack.trackID];
    }
    return track == otherTrack;
}

- (void)replaceCurrentItem:(AVPlayerItem *)item withTrack:(TrackModel *)track {
    if (!item) {
        return;
    }

    if (self.player.currentItem) {
        @try {
            [self.player.currentItem removeObserver:self forKeyPath:@"status"];
        } @catch (NSException *exception) {
        }
    }

    [item addObserver:self forKeyPath:@"status" options:NSKeyValueObservingOptionNew context:nil];
    [self.player replaceCurrentItemWithPlayerItem:item];
    [self.player play];
    self.isPlaying = YES;

    [self addTrackToHistory:track];
    [self autoCacheTrackIfNeeded:track];

    [[NSNotificationCenter defaultCenter] postNotificationName:@"PlayerStateChanged" object:nil];
    [[NSNotificationCenter defaultCenter] postNotificationName:@"TrackDidPlayNotification" object:track];
}

- (void)addTrackToHistory:(TrackModel *)track {
    if (track.trackID.length == 0) return;
    
    [[PlayHistoryModel shared]
     addPlayHistoryWithTrackID:track.trackID.integerValue
     trackName:track.trackName ?: @""
     artist:track.artist ?: @""
     imageURL:track.imageURL ?: @""
     playURL:track.playURL ?: @""];
}

- (void)autoCacheTrackIfNeeded:(TrackModel *)track {
    if (track.trackID.length == 0 || track.playURL.length == 0) {
        return;
    }

    if ([[NSFileManager defaultManager] fileExistsAtPath:track.playURL]) {
        return;
    }

    if (self.resourceLoaderDelegate.rangeSupported) {
        return;
    }

    [[CacheManager sharedManager] cacheTrack:track];
}

- (void)addTimeObserver:(void(^)(NSTimeInterval current, NSTimeInterval total))block {
    if (self.timeObserver) {
        [self.player removeTimeObserver:self.timeObserver];
        self.timeObserver = nil;
    }
    
    __weak typeof(self) weakSelf = self;
    CMTime interval = CMTimeMake(1, 1);
    
    self.timeObserver = [self.player addPeriodicTimeObserverForInterval:interval queue:dispatch_get_main_queue() usingBlock:^(CMTime time) {
        if (weakSelf.isSeeking) return;
        
        float current = CMTimeGetSeconds(time);
        float total = CMTimeGetSeconds(weakSelf.player.currentItem.duration);

        if (isnan(current) || isinf(current) || current < 0) {
            current = 0;
        }

        if (total > 0 && !isnan(total) && !isinf(total)) {
            block(current, total);
        }
    }];
}

- (void)seekTo:(CGFloat)progress {
    if (!self.player || !self.player.currentItem) return;
    
    self.isSeeking = YES;
    
    float total = CMTimeGetSeconds(self.player.currentItem.duration);
    if (total <= 0 || isnan(total) || isinf(total)) {
        self.isSeeking = NO;
        return;
    }
    
    CMTime time = CMTimeMakeWithSeconds(total * progress, NSEC_PER_SEC);
    
    __weak typeof(self) weakSelf = self;
    [self.player seekToTime:time toleranceBefore:kCMTimeZero toleranceAfter:kCMTimeZero completionHandler:^(BOOL finished) {
        weakSelf.isSeeking = NO;
    }];
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSKeyValueChangeKey,id> *)change context:(void *)context {
    if ([keyPath isEqualToString:@"status"]) {
        AVPlayerItem *item = (AVPlayerItem *)object;
        if (item.status == AVPlayerItemStatusFailed) {
            NSLog(@"加载失败：%@", item.error);
        } else if (item.status == AVPlayerItemStatusReadyToPlay) {
            NSLog(@"加载成功：%@", self.currentTrack.trackName);
        }
    } else if ([keyPath isEqualToString:@"rate"]) {
        self.isPlaying = (self.player.rate > 0);
        [[NSNotificationCenter defaultCenter] postNotificationName:@"PlayerStateChanged" object:nil];
    }
}

- (void)dealloc {
    [self.resourceLoaderDelegate cancelLoading];
    [self.player removeObserver:self forKeyPath:@"rate"];
    if (self.player.currentItem) {
        [self.player.currentItem removeObserver:self forKeyPath:@"status"];
    }
    if (self.timeObserver) {
        [self.player removeTimeObserver:self.timeObserver];
    }
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
