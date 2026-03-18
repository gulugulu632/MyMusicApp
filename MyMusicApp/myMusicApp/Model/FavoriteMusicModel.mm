//
//  FavoriteMusicModel.mm
//  myMusicApp
//
//  Created by mac on 2026/3/4.
//

#import "FavoriteMusicModel.h"
#import "FavoriteMusicModel+WCTTableCoding.h"
#import <WCDBObjc/WCDBObjc.h>

@interface FavoriteMusicModel ()

@property (nonatomic, strong) WCTDatabase *database;
@property (nonatomic, strong) NSString *tableName;

@end

@implementation FavoriteMusicModel

WCDB_IMPLEMENTATION(FavoriteMusicModel)
WCDB_SYNTHESIZE(trackID)
WCDB_SYNTHESIZE(trackName)
WCDB_SYNTHESIZE(artist)
WCDB_SYNTHESIZE(imageURL)
WCDB_SYNTHESIZE(playURL)
WCDB_SYNTHESIZE(favoriteTime)
WCDB_PRIMARY(trackID)

static FavoriteMusicModel *sharedInstance = nil;

+ (instancetype)shared {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[FavoriteMusicModel alloc] init];
        [sharedInstance setupDatabase];
    });
    return sharedInstance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        self.tableName = @"FavoriteMusic";
    }
    return self;
}

- (void)setupDatabase {
    NSString *docPath = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    NSString *dbPath = [docPath stringByAppendingPathComponent:@"MusicPlayer.db"];
    
    self.database = [[WCTDatabase alloc] initWithPath:dbPath];
    
    BOOL result = [self.database createTable:self.tableName
                                   withClass:FavoriteMusicModel.class];
    if (!result) {
        NSLog(@"创建收藏表失败");
    }
}

- (BOOL)addFavoriteWithTrackID:(NSInteger)trackID
                      trackName:(NSString *)trackName
                        artist:(NSString *)artist
                      imageURL:(NSString *)imageURL
                       playURL:(NSString *)playURL {
    
    if (!self.database) {
        return NO;
    }
    
    if ([self isFavorite:trackID]) {
        return YES;
    }
    
    FavoriteMusicModel *model = [[FavoriteMusicModel alloc] init];
    model.trackID = @(trackID);
    model.trackName = trackName;
    model.artist = artist;
    model.imageURL = imageURL;
    model.playURL = playURL;
    model.favoriteTime = [NSDate date];
    
    BOOL success = [self.database insertObject:model
                                     intoTable:self.tableName];
    
    if (success) {
        NSLog(@"收藏成功: %@", trackName);
        
        [[NSNotificationCenter defaultCenter]
         postNotificationName:@"TrackDidFavoriteNotification"
         object:nil
         userInfo:@{@"trackID": @(trackID), @"isFavorite": @(YES)}];
    }
    
    return success;
}

- (BOOL)removeFavorite:(NSInteger)trackID {
    if (!self.database) return NO;
    
    BOOL success = [self.database deleteFromTable:self.tableName
                                            where:FavoriteMusicModel.trackID == trackID];
    
    if (success) {
        NSLog(@"取消收藏: %ld", (long)trackID);
        
        [[NSNotificationCenter defaultCenter]
         postNotificationName:@"TrackDidFavoriteNotification"
         object:nil
         userInfo:@{@"trackID": @(trackID), @"isFavorite": @(NO)}];
    }
    
    return success;
}

- (BOOL)deleteAllModels {
    if (!self.database) return NO;
    
    BOOL success = [self.database deleteFromTable:self.tableName];
    
    if (success) {
        NSLog(@"删除所有收藏记录");
        
        [[NSNotificationCenter defaultCenter]
         postNotificationName:@"TrackDidFavoriteNotification"
         object:nil];
    }
    
    return success;
}

- (BOOL)isFavorite:(NSInteger)trackID {
    if (!self.database) return NO;
    
    FavoriteMusicModel *model =
    [self.database getObjectOfClass:FavoriteMusicModel.class
                          fromTable:self.tableName
                              where:FavoriteMusicModel.trackID == trackID];
    
    return model != nil;
}

- (nullable FavoriteMusicModel *)getFavorite:(NSInteger)trackID {
    if (!self.database) {
        return nil;
    }
    
    return [self.database getObjectOfClass:FavoriteMusicModel.class
                                  fromTable:self.tableName
                                      where:FavoriteMusicModel.trackID == trackID];
}

- (NSArray<FavoriteMusicModel *> *)getAllFavorites {
    if (!self.database) {
        return @[];
    }
    
    return [self.database getObjectsOfClass:FavoriteMusicModel.class
                                   fromTable:self.tableName];
}

- (NSInteger)getFavoritesCount {
    if (!self.database) return 0;
    
    NSArray *all = [self getAllFavorites];
    return all.count;
}

@end
