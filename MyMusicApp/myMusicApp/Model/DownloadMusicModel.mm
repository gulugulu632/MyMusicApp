//
//  DownloadMusicModel.mm
//  myMusicApp
//
//  Created by mac on 2026/3/4.
//

#import "DownloadMusicModel.h"
#import "DownloadMusicModel+WCTTableCoding.h"
#import <WCDBObjc/WCDBObjc.h>

@interface DownloadMusicModel ()

@property (nonatomic, strong) WCTDatabase *database;
@property (nonatomic, strong) NSString *tableName;

@end

@implementation DownloadMusicModel

WCDB_IMPLEMENTATION(DownloadMusicModel)
WCDB_SYNTHESIZE(trackID)
WCDB_SYNTHESIZE(trackName)
WCDB_SYNTHESIZE(artist)
WCDB_SYNTHESIZE(imageURL)
WCDB_SYNTHESIZE(playURL)
WCDB_SYNTHESIZE(localFilePath)
WCDB_SYNTHESIZE(downloadTime)
WCDB_SYNTHESIZE(isFavorite)
WCDB_PRIMARY(trackID)

static DownloadMusicModel *sharedInstance = nil;

+ (instancetype)shared {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[DownloadMusicModel alloc] init];
        [sharedInstance setupDatabase];
    });
    return sharedInstance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        self.tableName = @"DownloadMusic";
    }
    return self;
}

- (void)setupDatabase {
    NSString *docPath = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    NSString *dbPath = [docPath stringByAppendingPathComponent:@"MusicPlayer.db"];
    self.database = [[WCTDatabase alloc] initWithPath:dbPath];
    
    BOOL result = [self.database createTable:self.tableName withClass:DownloadMusicModel.class];
    if (!result) {
        NSLog(@"创建下载表失败");
    }
}

- (BOOL)addDownloadWithTrackID:(NSInteger)trackID
                      trackName:(NSString *)trackName
                        artist:(NSString *)artist
                      imageURL:(NSString *)imageURL
                       playURL:(NSString *)playURL
                 localFilePath:(NSString *)localFilePath {
    
    if (!self.database) return NO;
    
    // 如果已存在，先删除旧的
    if ([self isDownloaded:trackID]) {
        [self removeDownload:trackID];
    }
    
    DownloadMusicModel *model = [[DownloadMusicModel alloc] init];
    model.trackID = @(trackID);
    model.trackName = trackName;
    model.artist = artist;
    model.imageURL = imageURL;
    model.playURL = playURL;              // 保存网络URL
    model.localFilePath = localFilePath;   // 保存本地路径 ⭐
    model.downloadTime = [NSDate date];
    model.isFavorite = NO;
    
    BOOL success = [self.database insertObject:model intoTable:self.tableName];
    if (success) {
        NSLog(@"下载记录保存成功: %@, 本地路径: %@", trackName, localFilePath);
        
        [[NSNotificationCenter defaultCenter] postNotificationName:@"DownloadStatusChanged"
                                                            object:nil
                                                          userInfo:@{@"trackID": @(trackID),
                                                                     @"isDownloaded": @(YES)}];
    }
    return success;
}

- (BOOL)removeDownload:(NSInteger)trackID {
    if (!self.database) return NO;
    
    // 先获取文件路径，删除实际文件
    DownloadMusicModel *model = [self getDownload:trackID];
    if (model.localFilePath) {
        NSError *error = nil;
        [[NSFileManager defaultManager] removeItemAtPath:model.localFilePath error:&error];
        if (error) {
            NSLog(@"删除本地文件失败: %@", error.localizedDescription);
        } else {
            NSLog(@"删除本地文件成功: %@", model.localFilePath);
        }
    }
    
    BOOL success = [self.database deleteFromTable:self.tableName
                                            where:DownloadMusicModel.trackID == trackID];
    if (success) {
        NSLog(@"删除下载记录: %ld", (long)trackID);
        
        [[NSNotificationCenter defaultCenter] postNotificationName:@"DownloadStatusChanged"
                                                            object:nil
                                                          userInfo:@{@"trackID": @(trackID),
                                                                     @"isDownloaded": @(NO)}];
    }
    return success;
}

- (BOOL)removeAllDownloads {
    if (!self.database) return NO;
    
    // 删除所有本地文件
    NSArray *allDownloads = [self getAllDownloads];
    for (DownloadMusicModel *model in allDownloads) {
        if (model.localFilePath) {
            [[NSFileManager defaultManager] removeItemAtPath:model.localFilePath error:nil];
        }
    }
    
    BOOL success = [self.database deleteFromTable:self.tableName];
    if (success) {
        NSLog(@"删除所有下载记录");
        
        [[NSNotificationCenter defaultCenter] postNotificationName:@"DownloadStatusChanged"
                                                            object:nil
                                                          userInfo:nil];
    }
    return success;
}

- (BOOL)isDownloaded:(NSInteger)trackID {
    if (!self.database) return NO;
    
    DownloadMusicModel *model = [self.database getObjectOfClass:DownloadMusicModel.class
                                                       fromTable:self.tableName
                                                           where:DownloadMusicModel.trackID == trackID];
    
    // 检查文件是否真实存在
    if (model && model.localFilePath) {
        BOOL fileExists = [[NSFileManager defaultManager] fileExistsAtPath:model.localFilePath];
        if (!fileExists) {
            // 文件不存在，删除数据库记录
            [self removeDownload:trackID];
            return NO;
        }
        return YES;
    }
    return NO;
}

- (nullable DownloadMusicModel *)getDownload:(NSInteger)trackID {
    if (!self.database) return nil;
    
    return [self.database getObjectOfClass:DownloadMusicModel.class
                                  fromTable:self.tableName
                                      where:DownloadMusicModel.trackID == trackID];
}

- (NSArray<DownloadMusicModel *> *)getAllDownloads {
    if (!self.database) return @[];
    
    NSArray *all = [self.database getObjectsOfClass:DownloadMusicModel.class
                                           fromTable:self.tableName];
    
    // 过滤掉文件不存在的记录
    NSMutableArray *validDownloads = [NSMutableArray array];
    for (DownloadMusicModel *model in all) {
        if (model.localFilePath &&
            [[NSFileManager defaultManager] fileExistsAtPath:model.localFilePath]) {
            [validDownloads addObject:model];
        } else {
            // 文件不存在，自动删除记录
            [self removeDownload:model.trackID.integerValue];
        }
    }
    
    return validDownloads;
}

- (NSInteger)getDownloadsCount {
    NSArray *all = [self getAllDownloads];
    return all.count;
}

- (long long)getTotalDownloadSize {
    NSArray *allDownloads = [self getAllDownloads];
    long long totalSize = 0;
    
    for (DownloadMusicModel *model in allDownloads) {
        if (model.localFilePath) {
            NSDictionary *attrs = [[NSFileManager defaultManager] attributesOfItemAtPath:model.localFilePath error:nil];
            totalSize += attrs.fileSize;
        }
    }
    
    return totalSize;
}

- (BOOL)updateFavoriteStatus:(NSInteger)trackID isFavorite:(BOOL)isFavorite {
    if (!self.database) return NO;
    
    DownloadMusicModel *model = [self getDownload:trackID];
    if (!model) return NO;
    
    model.isFavorite = isFavorite;
    
    return [self.database updateTable:self.tableName
                        setProperties:DownloadMusicModel.isFavorite
                             toObject:model
                                where:DownloadMusicModel.trackID == trackID];
}

@end
