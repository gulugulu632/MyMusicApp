//
//  CacheManager.h
//  myMusicApp
//
//  Created by mac on 2026/3/3.
//

#import <Foundation/Foundation.h>
#import "TrackModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface CacheManager : NSObject

+ (instancetype)sharedManager;

// 缓存管理
- (void)cacheTrack:(TrackModel *)track;                    // 缓存歌曲（自动触发）
- (nullable NSString *)getCachedPathForTrackID:(NSString *)trackID;  // 获取缓存路径
- (BOOL)isTrackCached:(NSString *)trackID;                 // 是否已缓存
- (NSArray<TrackModel *> *)getAllCachedTracks;             // 获取所有已缓存的歌曲

// 缓存清理
- (void)cleanOldCachesToMaxCount:(NSInteger)maxCount;      // 清理到指定数量
- (void)cleanAllCaches;                                     // 清理所有缓存

@end

NS_ASSUME_NONNULL_END
