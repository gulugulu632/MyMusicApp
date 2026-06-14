//
//  PlaylistFavoriteModel.mm
//  myMusicApp
//
//  Created by mac on 2026/3/16.
//

#import "PlaylistFavoriteModel.h"
#import "PlaylistFavoriteModel+WCTTableCoding.h"
#import <WCDBObjc/WCDBObjc.h>

@interface PlaylistFavoriteModel ()

@property (nonatomic, strong) WCTDatabase *database;
@property (nonatomic, strong) NSString *tableName;

@end

@implementation PlaylistFavoriteModel

WCDB_IMPLEMENTATION(PlaylistFavoriteModel)
WCDB_SYNTHESIZE(playlistID)
WCDB_SYNTHESIZE(playlistName)
WCDB_SYNTHESIZE(imageURL)
WCDB_SYNTHESIZE(playlistDescription)
WCDB_SYNTHESIZE(favoriteTime)
WCDB_PRIMARY(playlistID)

static PlaylistFavoriteModel *sharedInstance = nil;

+ (instancetype)shared {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[PlaylistFavoriteModel alloc] init];
        [sharedInstance setupDatabase];
    });
    return sharedInstance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        self.tableName = @"FavoritePlaylists";
    }
    return self;
}

- (void)setupDatabase {
    NSString *docPath = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    NSString *dbPath = [docPath stringByAppendingPathComponent:@"MusicPlayer.db"];
    
    self.database = [[WCTDatabase alloc] initWithPath:dbPath];
    
    BOOL result = [self.database createTable:self.tableName withClass:PlaylistFavoriteModel.class];
    if (!result) {
        NSLog(@"创建歌单收藏表失败");
    }
}

- (BOOL)addFavoritePlaylistWithID:(NSString *)playlistID
                             name:(NSString *)playlistName
                         imageURL:(NSString *)imageURL
                      description:(NSString *)playlistDescription {
    if (!self.database || playlistID.length == 0) {
        return NO;
    }
    
    if ([self isFavoritePlaylist:playlistID]) {
        return YES;
    }
    
    PlaylistFavoriteModel *model = [[PlaylistFavoriteModel alloc] init];
    model.playlistID = playlistID;
    model.playlistName = playlistName ?: @"";
    model.imageURL = imageURL ?: @"";
    model.playlistDescription = playlistDescription ?: @"";
    model.favoriteTime = [NSDate date];
    
    BOOL success = [self.database insertObject:model intoTable:self.tableName];
    if (success) {
        NSLog(@"收藏歌单成功: %@", playlistName);
        [[NSNotificationCenter defaultCenter] postNotificationName:@"PlaylistFavoriteChanged"
                                                            object:nil
                                                          userInfo:@{@"playlistID": playlistID,
                                                                     @"isFavorite": @(YES)}];
    }
    return success;
}

- (BOOL)removeFavoritePlaylist:(NSString *)playlistID {
    if (!self.database || playlistID.length == 0) {
        return NO;
    }
    
    BOOL success = [self.database deleteFromTable:self.tableName
                                            where:PlaylistFavoriteModel.playlistID == playlistID];
    if (success) {
        NSLog(@"取消收藏歌单: %@", playlistID);
        [[NSNotificationCenter defaultCenter] postNotificationName:@"PlaylistFavoriteChanged"
                                                            object:nil
                                                          userInfo:@{@"playlistID": playlistID,
                                                                     @"isFavorite": @(NO)}];
    }
    return success;
}

- (BOOL)isFavoritePlaylist:(NSString *)playlistID {
    if (!self.database || playlistID.length == 0) {
        return NO;
    }
    
    PlaylistFavoriteModel *model =
    [self.database getObjectOfClass:PlaylistFavoriteModel.class
                          fromTable:self.tableName
                              where:PlaylistFavoriteModel.playlistID == playlistID];
    return model != nil;
}

- (nullable PlaylistFavoriteModel *)getFavoritePlaylist:(NSString *)playlistID {
    if (!self.database || playlistID.length == 0) {
        return nil;
    }
    
    return [self.database getObjectOfClass:PlaylistFavoriteModel.class
                                  fromTable:self.tableName
                                      where:PlaylistFavoriteModel.playlistID == playlistID];
}

- (NSArray<PlaylistFavoriteModel *> *)getAllFavoritePlaylists {
    if (!self.database) {
        return @[];
    }
    
    return [self.database getObjectsOfClass:PlaylistFavoriteModel.class
                                   fromTable:self.tableName];
}

- (NSInteger)getFavoritePlaylistsCount {
    return [self getAllFavoritePlaylists].count;
}

@end

