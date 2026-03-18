//
//  CacheRecordModel.h
//  myMusicApp
//
//  Created by mac on 2026/3/12.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CacheRecordModel : NSObject

@property (nonatomic, copy) NSString *trackID;
@property (nonatomic, copy) NSString *trackName;
@property (nonatomic, copy) NSString *artist;
@property (nonatomic, copy) NSString *imageURL;
@property (nonatomic, copy) NSString *localFilePath;
@property (nonatomic, strong) NSDate *lastAccessTime;
@property (nonatomic, assign) NSInteger accessCount;
@property (nonatomic, strong) NSDate *cacheTime;

+ (instancetype)shared;

- (BOOL)addCacheWithTrackID:(NSString *)trackID
                  trackName:(NSString *)trackName
                     artist:(NSString *)artist
                   imageURL:(NSString *)imageURL
              localFilePath:(NSString *)localFilePath;

- (BOOL)removeCache:(NSString *)trackID;

- (BOOL)isCached:(NSString *)trackID;

- (nullable CacheRecordModel *)getCache:(NSString *)trackID;

- (NSArray<CacheRecordModel *> *)getAllCaches;

- (NSInteger)getCacheCount;

- (BOOL)updateAccessTime:(NSString *)trackID;

- (BOOL)deleteOldestCaches:(NSInteger)keepCount;

@end

NS_ASSUME_NONNULL_END
