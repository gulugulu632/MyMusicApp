//
//  CacheRecordModel.h
//  myMusicApp
//
//  Created by mac on 2026/3/12.
//

#import <Foundation/Foundation.h>

@interface CacheRecordModel : NSObject

// 歌曲唯一主键
@property (nonatomic, copy) NSString *trackID;
// 歌曲信息
@property (nonatomic, copy) NSString *trackName;
@property (nonatomic, copy) NSString *artist;
@property (nonatomic, copy) NSString *imageURL;
// 本地缓存音频路径
@property (nonatomic, copy) NSString *localFilePath;
// 缓存生成时间
@property (nonatomic, strong) NSDate *cacheTime;
// 最后访问时间
@property (nonatomic, strong) NSDate *lastAccessTime;
// 访问次数
@property (nonatomic, assign) NSInteger accessCount;

+ (instancetype)shared;

- (BOOL)addCacheWithTrackID:(NSString *)trackID trackName:(NSString *)trackName artist:(NSString *)artist imageURL:(NSString *)imageURL localFilePath:(NSString *)localFilePath;

- (BOOL)removeCache:(NSString *)trackID;

- (BOOL)isCached:(NSString *)trackID;

- (nullable CacheRecordModel *)getCache:(NSString *)trackID;

- (NSArray<CacheRecordModel *> *)getAllCaches;

- (NSInteger)getCacheCount;

- (BOOL)updateAccessTime:(NSString *)trackID;

- (BOOL)deleteOldestCaches:(NSInteger)keepCount;

@end
