//
//  CacheRecordModel.mm
//  myMusicApp
//
//  Created by mac on 2026/3/12.
//

#import "CacheRecordModel.h"
#import "CacheRecordModel+WCTTableCoding.h"
#import <WCDBObjc/WCDBObjc.h>

@interface CacheRecordModel ()

@property (nonatomic, strong) WCTDatabase *database;
@property (nonatomic, strong) NSString *tableName;

- (void)postCacheStatusChangedWithUserInfo:(NSDictionary *)userInfo;

@end

@implementation CacheRecordModel

WCDB_IMPLEMENTATION(CacheRecordModel)

WCDB_SYNTHESIZE(trackID)
WCDB_SYNTHESIZE(trackName)
WCDB_SYNTHESIZE(artist)
WCDB_SYNTHESIZE(imageURL)
WCDB_SYNTHESIZE(localFilePath)
WCDB_SYNTHESIZE(lastAccessTime)
WCDB_SYNTHESIZE(accessCount)
WCDB_SYNTHESIZE(cacheTime)

WCDB_PRIMARY(trackID)

static CacheRecordModel *sharedInstance = nil;

+ (instancetype)shared {
    
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[CacheRecordModel alloc] init];
        [sharedInstance setupDatabase];
    });
    
    return sharedInstance;
}

- (instancetype)init {
    
    self = [super init];
    
    if (self) {
        self.tableName = @"CacheRecord";
    }
    
    return self;
}

#pragma mark - Database

- (void)setupDatabase {
    
    NSString *docPath =
    NSSearchPathForDirectoriesInDomains(NSDocumentDirectory,
                                        NSUserDomainMask,
                                        YES).firstObject;
    
    NSString *dbPath =
    [docPath stringByAppendingPathComponent:@"MusicPlayer.db"];
    
    self.database = [[WCTDatabase alloc] initWithPath:dbPath];
    
    BOOL result =
    [self.database createTable:self.tableName
                     withClass:CacheRecordModel.class];
    
    if (!result) {
        NSLog(@"创建缓存记录表失败");
    }
}

#pragma mark - Cache

- (BOOL)addCacheWithTrackID:(NSString *)trackID
                  trackName:(NSString *)trackName
                     artist:(NSString *)artist
                   imageURL:(NSString *)imageURL
              localFilePath:(NSString *)localFilePath {
    
    if (!self.database) return NO;
    
    CacheRecordModel *model = [self getCache:trackID];
    NSDate *now = [NSDate date];
    
    if (model) {
        model.trackName = trackName;
        model.artist = artist;
        model.imageURL = imageURL;
        model.localFilePath = localFilePath;
        model.lastAccessTime = now;
        model.accessCount = model.accessCount + 1;
        model.cacheTime = now;
        
        BOOL success = [self.database updateTable:self.tableName setProperties:{CacheRecordModel.trackName,
            CacheRecordModel.artist,
            CacheRecordModel.imageURL,
            CacheRecordModel.localFilePath,
            CacheRecordModel.lastAccessTime,
            CacheRecordModel.accessCount,
            CacheRecordModel.cacheTime} toObject:model where:CacheRecordModel.trackID == trackID];
        
        if (success) {
            NSLog(@"缓存记录更新成功: %@", trackName);
            [self postCacheStatusChangedWithUserInfo:@{@"trackID": trackID, @"isCached": @(YES)}];
        }
        return success;
    }
    
    model = [[CacheRecordModel alloc] init];
    model.trackID = trackID;
    model.trackName = trackName;
    model.artist = artist;
    model.imageURL = imageURL;
    model.localFilePath = localFilePath;
    model.lastAccessTime = now;
    model.accessCount = 1;
    model.cacheTime = now;
    
    BOOL success =
    [self.database insertObject:model
                      intoTable:self.tableName];
    
    if (success) {
        
        NSLog(@"缓存记录保存成功: %@", trackName);
        
        [self postCacheStatusChangedWithUserInfo:@{
            @"trackID": trackID,
            @"isCached": @(YES)
        }];
    }
    
    return success;
}

- (BOOL)removeCache:(NSString *)trackID {
    
    if (!self.database) return NO;
    
    BOOL success =
    [self.database deleteFromTable:self.tableName
                             where:CacheRecordModel.trackID == trackID];
    
    if (success) {
        
        NSLog(@"删除缓存记录: %@", trackID);
        
        [self postCacheStatusChangedWithUserInfo:@{
            @"trackID": trackID,
            @"isCached": @(NO)
        }];
    }
    
    return success;
}

- (BOOL)removeAllCaches {
    
    if (!self.database) return NO;
    
    BOOL success =
    [self.database deleteFromTable:self.tableName];
    
    if (success) {
        
        NSLog(@"删除所有缓存记录");
        
        [self postCacheStatusChangedWithUserInfo:nil];
    }
    
    return success;
}

- (void)postCacheStatusChangedWithUserInfo:(NSDictionary *)userInfo {
    dispatch_async(dispatch_get_main_queue(), ^{
        [[NSNotificationCenter defaultCenter] postNotificationName:@"CacheStatusChanged"
                                                            object:nil
                                                          userInfo:userInfo];
    });
}

#pragma mark - Query

- (BOOL)isCached:(NSString *)trackID {
    
    if (!self.database) return NO;
    
    CacheRecordModel *model =
    [self.database getObjectOfClass:CacheRecordModel.class
                          fromTable:self.tableName
                              where:CacheRecordModel.trackID == trackID];
    
    return model != nil;
}

- (CacheRecordModel *)getCache:(NSString *)trackID {
    
    if (!self.database) return nil;
    
    return [self.database getObjectOfClass:CacheRecordModel.class
                                  fromTable:self.tableName
                                      where:CacheRecordModel.trackID == trackID];
}

- (NSArray<CacheRecordModel *> *)getAllCaches {
    
    if (!self.database) return @[];
    
    return [self.database getObjectsOfClass:CacheRecordModel.class
                                  fromTable:self.tableName];
}

- (NSInteger)getCacheCount {
    
    if (!self.database) return 0;
    
    return [self getAllCaches].count;
}


- (BOOL)updateAccessTime:(NSString *)trackID {
    if (!self.database) {
        return NO;
    }
    
    CacheRecordModel *model = [self getCache:trackID];
    
    if (!model) {
        return NO;
    }
    
    model.lastAccessTime = [NSDate date];
    model.accessCount = model.accessCount + 1;
    
    return [self.database updateTable:self.tableName setProperties:{CacheRecordModel.lastAccessTime, CacheRecordModel.accessCount} toObject:model where:CacheRecordModel.trackID == trackID];
}

- (BOOL)deleteOldestCaches:(NSInteger)keepCount {
    
    if (!self.database) return NO;
    
    NSArray *allCaches = [self getAllCaches];
    
    if (allCaches.count <= keepCount) {
        return YES;
    }
    
    NSArray *sorted = [allCaches sortedArrayUsingComparator:^NSComparisonResult(CacheRecordModel *obj1, CacheRecordModel *obj2) {
        return [obj1.lastAccessTime ?: obj1.cacheTime compare:(obj2.lastAccessTime ?: obj2.cacheTime)];
    }];
    
    NSInteger deleteCount = sorted.count - keepCount;
    BOOL allSuccess = YES;
    
    for (NSInteger i = 0; i < deleteCount; i++) {
        CacheRecordModel *model = sorted[i];
        BOOL success = [self removeCache:model.trackID];
        if (!success) {
            allSuccess = NO;
        }
    }
    
    return allSuccess;
}

@end
