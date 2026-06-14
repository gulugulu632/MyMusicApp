//
//  CacheManager.m
//  myMusicApp
//
//  Created by mac on 2026/3/3.
//

#import "CacheManager.h"
#import "CacheRecordModel.h"
#import "StreamingAudioCacheManager.h"

#define DEFAULT_MAX_CACHE_COUNT 50  // 默认最大缓存数量
#define CACHE_THROTTLE_INTERVAL 2.0
#define CACHE_FOLDER_NAME @"MusicCache" // 缓存的歌曲都放在MusicCache这个文件夹里

// 私有扩展
@interface CacheManager ()

@property (nonatomic, strong) NSString *cacheDirectory;  // 缓存目录
@property (nonatomic, strong) dispatch_queue_t cacheQueue; // 串行队列，缓存排队执行，不崩溃
@property (nonatomic, assign) NSInteger maxCacheCount;
@property (nonatomic, strong) NSMutableSet<NSString *> *cachingTrackIDs;
@property (nonatomic, strong) NSMutableArray<TrackModel *> *pendingCacheTracks;
@property (nonatomic, strong) NSDate *lastCacheStartTime;
@property (nonatomic, assign) BOOL throttleTimerScheduled;

@end

@implementation CacheManager

+ (instancetype)sharedManager {
    static CacheManager *manager;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        manager = [[CacheManager alloc] init];
    });
    return manager;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _maxCacheCount = DEFAULT_MAX_CACHE_COUNT;
        _cacheQueue = dispatch_queue_create("com.musicplayer.cache", DISPATCH_QUEUE_SERIAL);
        _cachingTrackIDs = [NSMutableSet set];
        _pendingCacheTracks = [NSMutableArray array];
        [self setupCacheDirectory];
    }
    return self;
}

// 创建缓存文件夹
- (void)setupCacheDirectory {
    // 使用Caches目录，系统可能会清理
    NSString *cachesPath = NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject;
    _cacheDirectory = [cachesPath stringByAppendingPathComponent:CACHE_FOLDER_NAME];
    
    NSFileManager *fm = [NSFileManager defaultManager];
    if (![fm fileExistsAtPath:_cacheDirectory]) {
        NSError *error = nil;
        [fm createDirectoryAtPath:_cacheDirectory
       withIntermediateDirectories:YES
                        attributes:nil
                             error:&error];
        if (error) {
            NSLog(@"创建缓存目录失败: %@", error.localizedDescription);
        }
    }
}

// 播放歌曲时自动缓存
- (void)cacheTrack:(TrackModel *)track {
    if (!track || !track.trackID || !track.playURL) return;

    dispatch_async(self.cacheQueue, ^{
        if ([[NSFileManager defaultManager] fileExistsAtPath:track.playURL]) {
            return;
        }

        [self enqueueCacheTrackIfNeeded:track];
        [self processNextCacheTrackIfAllowed];
    });
}

- (void)enqueueCacheTrackIfNeeded:(TrackModel *)track {
    for (TrackModel *pendingTrack in self.pendingCacheTracks) {
        if ([pendingTrack.trackID isEqualToString:track.trackID]) {
            return;
        }
    }

    if ([self.cachingTrackIDs containsObject:track.trackID]) {
        return;
    }

    [self.pendingCacheTracks addObject:track];
}

- (void)processNextCacheTrackIfAllowed {
    if (self.pendingCacheTracks.count == 0) return;

    NSTimeInterval elapsed = self.lastCacheStartTime ? [[NSDate date] timeIntervalSinceDate:self.lastCacheStartTime] : CACHE_THROTTLE_INTERVAL;
    if (elapsed < CACHE_THROTTLE_INTERVAL) {
        [self scheduleThrottleTimerAfter:CACHE_THROTTLE_INTERVAL - elapsed];
        return;
    }

    TrackModel *track = self.pendingCacheTracks.firstObject;
    [self.pendingCacheTracks removeObjectAtIndex:0];
    [self startCacheTrack:track];
}

- (void)scheduleThrottleTimerAfter:(NSTimeInterval)delay {
    if (self.throttleTimerScheduled) return;

    self.throttleTimerScheduled = YES;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delay * NSEC_PER_SEC)), self.cacheQueue, ^{
        self.throttleTimerScheduled = NO;
        [self processNextCacheTrackIfAllowed];
    });
}

- (void)startCacheTrack:(TrackModel *)track {
    [self.cachingTrackIDs addObject:track.trackID];

    NSString *cachedPath = [self getCachedPathForTrackID:track.trackID];
    if (cachedPath.length > 0) {
        [[CacheRecordModel shared] updateAccessTime:track.trackID];
        [self finishCachingTrackID:track.trackID];
        [self processNextCacheTrackIfAllowed];
        return;
    }

    NSInteger currentCount = [[CacheRecordModel shared] getCacheCount];
    if (currentCount >= self.maxCacheCount) {
        [self cleanOldCachesToMaxCount:self.maxCacheCount - 1];
    }

    self.lastCacheStartTime = [NSDate date];
    [self downloadAndCacheTrack:track];
}

- (nullable NSString *)getCachedPathForTrackID:(NSString *)trackID {
    if (!trackID) return nil;

    CacheRecordModel *record = [[CacheRecordModel shared] getCache:trackID];
    if (record && record.localFilePath) {
        if ([self isUsableFileAtPath:record.localFilePath]) {
            [[CacheRecordModel shared] updateAccessTime:trackID];
            return record.localFilePath;
        } else {
            [[CacheRecordModel shared] removeCache:trackID];
        }
    }

    return [StreamingAudioCacheManager streamCachePathForTrackID:trackID];
}

- (BOOL)isTrackCached:(NSString *)trackID {
    if (!trackID) return NO;
    
    CacheRecordModel *record = [[CacheRecordModel shared] getCache:trackID];
    if (record && record.localFilePath) {
        if ([self isUsableFileAtPath:record.localFilePath]) {
            return YES;
        } else {
            [[CacheRecordModel shared] removeCache:trackID];
        }
    }
    return [StreamingAudioCacheManager isStreamCacheCompleteForTrackID:trackID];
}

- (NSArray<TrackModel *> *)getAllCachedTracks {
    NSArray *records = [[CacheRecordModel shared] getAllCaches];
    NSMutableArray *tracks = [NSMutableArray array];
    
    for (CacheRecordModel *record in records) {
        if ([self isUsableFileAtPath:record.localFilePath]) {
            TrackModel *track = [[TrackModel alloc] init];
            track.trackID = record.trackID;
            track.trackName = record.trackName;
            track.artist = record.artist;
            track.imageURL = record.imageURL;
            track.playURL = record.localFilePath;
            track.isCached = YES;
            [tracks addObject:track];
        } else {
            [[CacheRecordModel shared] removeCache:record.trackID];
        }
    }
    
    return tracks;
}

// 当缓存满时，清理掉最久没听的旧缓存
- (void)cleanOldCachesToMaxCount:(NSInteger)maxCount {
    NSArray *records = [[CacheRecordModel shared] getAllCaches];
    // 缓存没满时不用清理
    if (records.count <= maxCount) {
        return;
    }
    
    // LRU算法本体：最后访问时间越旧，越优先淘汰
    NSArray *sorted = [records sortedArrayUsingComparator:^NSComparisonResult(CacheRecordModel *obj1, CacheRecordModel *obj2) {

        // 处理第一个缓存时间
        NSDate *date1;
        if (obj1.lastAccessTime) {
            date1 = obj1.lastAccessTime;
        } else if (obj1.cacheTime) {
            date1 = obj1.cacheTime;
        } else {
            date1 = [NSDate distantPast];
        }

        // 处理第二个缓存时间
        NSDate *date2;
        if (obj2.lastAccessTime) {
            date2 = obj2.lastAccessTime;
        } else if (obj2.cacheTime) {
            date2 = obj2.cacheTime;
        } else {
            date2 = [NSDate distantPast];
        }

        // 比较时间，优先删除排在最前面的旧缓存
        return [date1 compare:date2];
    }];
    
    // 计算要删除多少首才能回到上限以内
    NSInteger deleteCount = records.count - maxCount;
    for (NSInteger i = 0; i < deleteCount; i++) {
        CacheRecordModel *record = sorted[i];
        
        NSError *error = nil;
        // 删除本地缓存音频文件
        [[NSFileManager defaultManager] removeItemAtPath:record.localFilePath error:&error];
        if (error) {
            NSLog(@"删除缓存文件失败: %@", error.localizedDescription);
        }
        // 删除数据库里的缓存记录
        [[CacheRecordModel shared] removeCache:record.trackID];
        NSLog(@"淘汰缓存: %@", record.trackName);
    }
}

// 清空所有缓存
- (void)cleanAllCaches {
    dispatch_async(self.cacheQueue, ^{
        NSArray *records = [[CacheRecordModel shared] getAllCaches];
        
        for (CacheRecordModel *record in records) {
            [[NSFileManager defaultManager] removeItemAtPath:record.localFilePath error:nil];
            [[CacheRecordModel shared] removeCache:record.trackID];
        }
        [StreamingAudioCacheManager cleanAllStreamCaches];

        NSLog(@"清理所有缓存");
    });
}


- (void)downloadAndCacheTrack:(TrackModel *)track {
    NSString *fileName = [NSString stringWithFormat:@"%@.mp3", track.trackID];
    NSString *filePath = [self.cacheDirectory stringByAppendingPathComponent:fileName];
    
    NSString *urlString = track.playURL ?: @"";
    if ([[NSFileManager defaultManager] fileExistsAtPath:urlString]) {
        [self finishCachingTrackID:track.trackID];
        [self processNextCacheTrackIfAllowed];
        return;
    }
    if ([urlString hasPrefix:@"http://"]) {
        urlString = [urlString stringByReplacingOccurrencesOfString:@"http://"
                                                         withString:@"https://"];
    }
    
    NSURL *url = [NSURL URLWithString:urlString];
    if (!url) {
        [self finishCachingTrackID:track.trackID];
        [self processNextCacheTrackIfAllowed];
        return;
    }
    
    NSURLSessionConfiguration *configuration = [NSURLSessionConfiguration defaultSessionConfiguration];
    configuration.timeoutIntervalForRequest = 30.0;
    configuration.timeoutIntervalForResource = 120.0;
    NSURLSession *session = [NSURLSession sessionWithConfiguration:configuration];
    
    NSURLSessionDownloadTask *task = [session downloadTaskWithURL:url completionHandler:^(NSURL *location, NSURLResponse *response, NSError *error) {
        dispatch_async(self.cacheQueue, ^{
            if (error) {
                NSLog(@"下载缓存失败: %@", error.localizedDescription);
                [self finishCachingTrackID:track.trackID];
                [session finishTasksAndInvalidate];
                [self processNextCacheTrackIfAllowed];
                return;
            }
            
            NSHTTPURLResponse *httpResponse = [response isKindOfClass:[NSHTTPURLResponse class]] ? (NSHTTPURLResponse *)response : nil;
            if (httpResponse && (httpResponse.statusCode < 200 || httpResponse.statusCode >= 300)) {
                NSLog(@"下载缓存失败，状态码: %ld", (long)httpResponse.statusCode);
                [self finishCachingTrackID:track.trackID];
                [session finishTasksAndInvalidate];
                [self processNextCacheTrackIfAllowed];
                return;
            }
            
            NSFileManager *fileManager = [NSFileManager defaultManager];
            [fileManager removeItemAtPath:filePath error:nil];
            
            NSError *moveError = nil;
            BOOL success = [fileManager moveItemAtURL:location toURL:[NSURL fileURLWithPath:filePath] error:&moveError];
            if (!success || ![self isUsableFileAtPath:filePath]) {
                NSLog(@"缓存文件保存失败: %@ %@", track.trackName, moveError.localizedDescription ?: @"文件为空");
                [self finishCachingTrackID:track.trackID];
                [session finishTasksAndInvalidate];
                [self processNextCacheTrackIfAllowed];
                return;
            }
            
            [[CacheRecordModel shared] addCacheWithTrackID:track.trackID
                                                 trackName:track.trackName
                                                    artist:track.artist
                                                  imageURL:track.imageURL
                                             localFilePath:filePath];
            
            NSLog(@"缓存成功: %@", track.trackName);
            [self finishCachingTrackID:track.trackID];
            [session finishTasksAndInvalidate];
            [self processNextCacheTrackIfAllowed];
        });
    }];
    [task resume];
}

- (BOOL)isUsableFileAtPath:(NSString *)path {
    if (path.length == 0) {
        return NO;
    }
    // 文件信息
    NSDictionary *attributes = [[NSFileManager defaultManager] attributesOfItemAtPath:path error:nil];
    NSNumber *fileSize = attributes[NSFileSize];
    return fileSize && fileSize.unsignedLongLongValue > 0;
}

- (void)finishCachingTrackID:(NSString *)trackID {
    if (trackID.length == 0) return;
    
    @synchronized (self.cachingTrackIDs) {
        [self.cachingTrackIDs removeObject:trackID];
    }
}

@end
