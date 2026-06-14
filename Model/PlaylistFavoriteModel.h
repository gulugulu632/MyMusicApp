//
//  PlaylistFavoriteModel.h
//  myMusicApp
//
//  Created by mac on 2026/3/16.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface PlaylistFavoriteModel : NSObject

@property (nonatomic, copy) NSString *playlistID;
@property (nonatomic, copy) NSString *playlistName;
@property (nonatomic, copy) NSString *imageURL;
@property (nonatomic, copy) NSString *playlistDescription;
@property (nonatomic, strong) NSDate *favoriteTime;

+ (instancetype)shared;

- (BOOL)addFavoritePlaylistWithID:(NSString *)playlistID
                             name:(NSString *)playlistName
                         imageURL:(NSString *)imageURL
                      description:(NSString *)playlistDescription;

- (BOOL)removeFavoritePlaylist:(NSString *)playlistID;

- (BOOL)isFavoritePlaylist:(NSString *)playlistID;

- (nullable PlaylistFavoriteModel *)getFavoritePlaylist:(NSString *)playlistID;

- (NSArray<PlaylistFavoriteModel *> *)getAllFavoritePlaylists;

- (NSInteger)getFavoritePlaylistsCount;

@end

NS_ASSUME_NONNULL_END

