//
//  PlayHistoryModel.mm
//  myMusicApp
//
//  Created by mac on 2026/3/1.
//

#import "PlayHistoryModel.h"
#import "PlayHistoryModel+WCTTableCoding.h"
#import <WCDBObjc/WCDBObjc.h>

@interface PlayHistoryModel ()

@property (nonatomic, strong) WCTDatabase *database;
@property (nonatomic, strong) NSString *tableName;

@end

@implementation PlayHistoryModel

WCDB_IMPLEMENTATION(PlayHistoryModel)
WCDB_SYNTHESIZE(trackID)
WCDB_SYNTHESIZE(trackName)
WCDB_SYNTHESIZE(artist)
WCDB_SYNTHESIZE(imageURL)
WCDB_SYNTHESIZE(playURL)
WCDB_SYNTHESIZE(playTime)
WCDB_PRIMARY(trackID)

static PlayHistoryModel *sharedInstance = nil;

+ (instancetype)shared {

    static dispatch_once_t onceToken;

    dispatch_once(&onceToken, ^{
        sharedInstance = [[PlayHistoryModel alloc] init];
        [sharedInstance setupDatabase];
    });

    return sharedInstance;
}

- (instancetype)init {

    self = [super init];

    if (self) {
        self.tableName = @"PlayHistory";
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
                     withClass:PlayHistoryModel.class];

    if (!result) {
        NSLog(@"创建播放历史表失败");
    }
}

#pragma mark - Add

- (BOOL)addPlayHistoryWithTrackID:(NSInteger)trackID
                        trackName:(NSString *)trackName
                           artist:(NSString *)artist
                         imageURL:(NSString *)imageURL
                          playURL:(NSString *)playURL {

    if (!self.database) return NO;

    PlayHistoryModel *model = [[PlayHistoryModel alloc] init];

    model.trackID = @(trackID);
    model.trackName = trackName;
    model.artist = artist;
    model.imageURL = imageURL;
    model.playURL = playURL;
    model.playTime = [NSDate date];

    BOOL success =
    [self.database insertOrReplaceObject:model
                               intoTable:self.tableName];

    if (success) {

        NSLog(@"添加播放历史: %@", trackName);

        [[NSNotificationCenter defaultCenter]
         postNotificationName:@"PlayHistoryUpdated"
         object:nil
         userInfo:@{
            @"trackID": @(trackID)
         }];
    }

    return success;
}

#pragma mark - Query

- (nullable PlayHistoryModel *)getHistory:(NSInteger)trackID {

    if (!self.database) return nil;

    return [self.database getObjectOfClass:PlayHistoryModel.class
                                  fromTable:self.tableName
                                      where:PlayHistoryModel.trackID == trackID];
}

- (NSArray<PlayHistoryModel *> *)getAllHistory {

    if (!self.database) return @[];

    NSArray<PlayHistoryModel *> *all =
    [self.database getObjectsOfClass:PlayHistoryModel.class
                           fromTable:self.tableName];
    
    // 按播放时间倒序（最新在前），避免依赖不同 WCDB 版本的排序 API
    return [all sortedArrayUsingComparator:^NSComparisonResult(PlayHistoryModel *obj1, PlayHistoryModel *obj2) {
        return [obj2.playTime compare:obj1.playTime];
    }];
}

#pragma mark - Delete

- (BOOL)deleteHistory:(NSInteger)trackID {

    if (!self.database) return NO;

    BOOL success =
    [self.database deleteFromTable:self.tableName
                             where:PlayHistoryModel.trackID == trackID];

    if (success) {

        NSLog(@"删除播放历史: %ld",(long)trackID);

        [[NSNotificationCenter defaultCenter]
         postNotificationName:@"PlayHistoryUpdated"
         object:nil
         userInfo:@{
            @"trackID": @(trackID)
         }];
    }

    return success;
}

- (BOOL)deleteAllHistory {

    if (!self.database) return NO;

    BOOL success =
    [self.database deleteFromTable:self.tableName];

    if (success) {

        NSLog(@"删除所有播放历史");

        [[NSNotificationCenter defaultCenter]
         postNotificationName:@"PlayHistoryUpdated"
         object:nil];
    }

    return success;
}

#pragma mark - Count

- (NSInteger)getHistoryCount {

    if (!self.database) return 0;

    NSArray *all = [self getAllHistory];

    return all.count;
}

@end
