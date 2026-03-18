//
//  CacheManager.m
//  myMusicApp
//
//  Created by mac on 2026/3/3.
//

#import "CacheManager.h"
#import "CacheRecordModel.h"

#define DEFAULT_MAX_CACHE_COUNT 50  // 默认最大缓存数量
#define CACHE_FOLDER_NAME @"MusicCache"

@interface CacheManager ()
@property (nonatomic, strong) NSString *cacheDirectory;  // 缓存目录
@property (nonatomic, strong) dispatch_queue_t cacheQueue;
@property (nonatomic, assign) NSInteger maxCacheCount;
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
        [self setupCacheDirectory];
    }
    return self;
}

#pragma mark - 初始化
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

#pragma mark - 公开方法
- (void)cacheTrack:(TrackModel *)track {
    if (!track || !track.trackID || !track.playURL) return;
    
    // 检查是否已缓存
    if ([self isTrackCached:track.trackID]) {
        // 更新访问时间
        [[CacheRecordModel shared] updateAccessTime:track.trackID];
        return;
    }
    
    dispatch_async(self.cacheQueue, ^{
        // 检查是否需要清理
        NSInteger currentCount = [[CacheRecordModel shared] getCacheCount];
        if (currentCount >= self.maxCacheCount) {
            [self cleanOldCachesToMaxCount:self.maxCacheCount - 1];
        }
        
        // 下载并缓存
        [self downloadAndCacheTrack:track];
    });
}

- (nullable NSString *)getCachedPathForTrackID:(NSString *)trackID {
    if (!trackID) return nil;
    
    CacheRecordModel *record = [[CacheRecordModel shared] getCache:trackID];
    if (record && record.localFilePath) {
        // 检查文件是否存在
        if ([[NSFileManager defaultManager] fileExistsAtPath:record.localFilePath]) {
            // 更新访问时间
            [[CacheRecordModel shared] updateAccessTime:trackID];
            return record.localFilePath;
        } else {
            // 文件不存在，删除记录
            [[CacheRecordModel shared] removeCache:trackID];
        }
    }
    return nil;
}

- (BOOL)isTrackCached:(NSString *)trackID {
    if (!trackID) return NO;
    
    CacheRecordModel *record = [[CacheRecordModel shared] getCache:trackID];
    if (record && record.localFilePath) {
        // 检查文件是否存在
        if ([[NSFileManager defaultManager] fileExistsAtPath:record.localFilePath]) {
            return YES;
        } else {
            // 文件不存在，删除记录
            [[CacheRecordModel shared] removeCache:trackID];
        }
    }
    return NO;
}

- (NSArray<TrackModel *> *)getAllCachedTracks {
    NSArray *records = [[CacheRecordModel shared] getAllCaches];
    NSMutableArray *tracks = [NSMutableArray array];
    
    for (CacheRecordModel *record in records) {
        // 检查文件是否存在
        if ([[NSFileManager defaultManager] fileExistsAtPath:record.localFilePath]) {
            TrackModel *track = [[TrackModel alloc] init];
            track.trackID = record.trackID;
            track.trackName = record.trackName;
            track.artist = record.artist;
            track.imageURL = record.imageURL;
            track.playURL = record.localFilePath;  // 使用本地路径
            [tracks addObject:track];
        } else {
            // 文件不存在，删除记录
            [[CacheRecordModel shared] removeCache:record.trackID];
        }
    }
    
    return tracks;
}

- (void)cleanOldCachesToMaxCount:(NSInteger)maxCount {
    dispatch_async(self.cacheQueue, ^{
        NSArray *records = [[CacheRecordModel shared] getAllCaches];
        if (records.count <= maxCount) return;
        
        // 按最后访问时间排序（最旧的在前）
        NSArray *sorted = [records sortedArrayUsingComparator:^NSComparisonResult(CacheRecordModel *obj1, CacheRecordModel *obj2) {
            return [obj1.lastAccessTime compare:obj2.lastAccessTime];
        }];
        
        NSInteger deleteCount = records.count - maxCount;
        for (NSInteger i = 0; i < deleteCount; i++) {
            CacheRecordModel *record = sorted[i];
            
            // 删除文件
            NSError *error = nil;
            [[NSFileManager defaultManager] removeItemAtPath:record.localFilePath error:&error];
            if (error) {
                NSLog(@"删除缓存文件失败: %@", error.localizedDescription);
            }
            
            // 删除数据库记录
            [[CacheRecordModel shared] removeCache:record.trackID];
            
            NSLog(@"淘汰缓存: %@", record.trackName);
        }
    });
}

- (void)cleanAllCaches {
    dispatch_async(self.cacheQueue, ^{
        NSArray *records = [[CacheRecordModel shared] getAllCaches];
        
        for (CacheRecordModel *record in records) {
            // 删除文件
            [[NSFileManager defaultManager] removeItemAtPath:record.localFilePath error:nil];
            // 删除记录
            [[CacheRecordModel shared] removeCache:record.trackID];
        }
        
        NSLog(@"清理所有缓存");
    });
}

#pragma mark - 私有方法
- (void)downloadAndCacheTrack:(TrackModel *)track {
    NSString *fileName = [NSString stringWithFormat:@"%@.mp3", track.trackID];
    NSString *filePath = [self.cacheDirectory stringByAppendingPathComponent:fileName];
    
    // 与 PlayerManager 一样，统一将 http 转为 https，避免 ATS 导致下载失败
    NSString *urlString = track.playURL ?: @"";
    if ([urlString hasPrefix:@"http://"]) {
        urlString = [urlString stringByReplacingOccurrencesOfString:@"http://"
                                                         withString:@"https://"];
    }
    
    NSURL *url = [NSURL URLWithString:urlString];
    if (!url) return;
    
    // 下载文件
    NSError *error = nil;
    NSData *data = [NSData dataWithContentsOfURL:url options:NSDataReadingMappedIfSafe error:&error];
    
    if (error) {
        NSLog(@"下载缓存失败: %@", error.localizedDescription);
        return;
    }
    
    if (data && data.length > 0) {
        BOOL success = [data writeToFile:filePath atomically:YES];
        if (success) {
            // 保存到数据库
            [[CacheRecordModel shared] addCacheWithTrackID:track.trackID
                                                  trackName:track.trackName
                                                     artist:track.artist
                                                   imageURL:track.imageURL
                                              localFilePath:filePath];
            
            NSLog(@"缓存成功: %@", track.trackName);
        } else {
            NSLog(@"缓存文件保存失败: %@", track.trackName);
        }
    }
}

@end
