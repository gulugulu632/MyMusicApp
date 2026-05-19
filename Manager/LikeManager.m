//
//  LikeManager.m
//  myMusicApp
//
//  Created by mac on 2026/3/3.
//

#import "LikeManager.h"
#import "TrackModel.h"
#import "FavoriteMusicModel.h"

@interface LikeManager ()

@property (nonatomic, strong) NSMutableArray<TrackModel *> *likedTracks;

@end

@implementation LikeManager

static LikeManager *sharedInstance = nil;

+ (instancetype)sharedManager {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[LikeManager alloc] init];
    });
    return sharedInstance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _likedTracks = [NSMutableArray array];
        [self loadLikedTracksFromDatabase];
    }
    return self;
}

- (void)loadLikedTracksFromDatabase {
    // 修复：调用 getAllFavorites 方法获取数组，而不是直接用 shared 实例
    NSArray *favorites = [[FavoriteMusicModel shared] getAllFavorites];
    
    // 确保返回的是数组
    if (![favorites isKindOfClass:[NSArray class]]) {
        NSLog(@"getAllFavorites 返回的不是数组");
        return;
    }
    
    for (FavoriteMusicModel *fav in favorites) {
        TrackModel *track = [[TrackModel alloc] init];
        track.trackID = [fav.trackID stringValue];
        track.trackName = fav.trackName;
        track.artist = fav.artist;
        track.imageURL = fav.imageURL;
        track.playURL = fav.playURL;
        [self.likedTracks addObject:track];
    }
    NSLog(@"从数据库加载收藏: %lu首", (unsigned long)self.likedTracks.count);
}

- (void)addToLiked:(TrackModel *)track {
    if (!track || !track.trackID) return;
    
    if ([self isTrackLiked:track.trackID]) {
        return;
    }
    
    [self.likedTracks addObject:track];
    
    [[FavoriteMusicModel shared] addFavoriteWithTrackID:[track.trackID integerValue]
                                               trackName:track.trackName
                                                 artist:track.artist
                                               imageURL:track.imageURL
                                                playURL:track.playURL];
    
    NSLog(@"收藏成功：%@", track.trackName);
    
    // 发送通知，包含完整的 track 信息
    [[NSNotificationCenter defaultCenter] postNotificationName:@"TrackDidFavoriteNotification"
                                                        object:nil
                                                      userInfo:@{@"track": track, @"isFavorite": @YES}];
}

- (void)removeFromLiked:(TrackModel *)track {
    if (!track || !track.trackID) {
        return;
    }
    
    TrackModel *trackToRemove = nil;
    for (TrackModel *t in self.likedTracks) {
        if ([t.trackID isEqualToString:track.trackID]) {
            trackToRemove = t;
            break;
        }
    }
    if (trackToRemove) {
        [self.likedTracks removeObject:trackToRemove];
    }
    
    [[FavoriteMusicModel shared] removeFavorite:[track.trackID integerValue]];
    
    NSLog(@"取消收藏成功：%@", track.trackName);
    
    [[NSNotificationCenter defaultCenter] postNotificationName:@"TrackDidFavoriteNotification"
                                                        object:nil
                                                      userInfo:@{@"trackID": track.trackID, @"isFavorite": @NO}];
}

- (BOOL)isTrackLiked:(NSString *)trackID {
    for (TrackModel *track in self.likedTracks) {
        if ([track.trackID isEqualToString:trackID]) {
            return YES;
        }
    }
    return NO;
}

- (NSArray<TrackModel *> *)getAllLikedTracks {
    return [self.likedTracks copy];
}

- (NSInteger)getTotalCount {
    return self.likedTracks.count;
}

- (void)clearAllLiked {
    [self.likedTracks removeAllObjects];
    [[FavoriteMusicModel shared] removeFavorite:self.likedTracks];
    NSLog(@"已清空所有收藏");
    
    [[NSNotificationCenter defaultCenter] postNotificationName:@"TrackDidFavoriteNotification" object:nil];
}

@end
