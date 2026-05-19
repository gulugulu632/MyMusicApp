//
//  PlaylistManager.m
//  myMusicApp
//
//  Created by mac on 2025/12/15.
//

#import "PlaylistManager.h"
#import "NetworkManager.h"
#import "CacheManager.h"

@implementation PlaylistManager

+ (instancetype)sharedManager {
    static PlaylistManager *manager;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        manager = [[PlaylistManager alloc] init];
    });
    return manager;
}

- (void)searchPlaylistsWithKeyword:(NSString*)keyword limit:(NSInteger)limit completion:(void(^)(NSArray<PlaylistModel *> *playlistIDs, NSError *error))completion {
    NSString *encodedKeyword = [keyword stringByAddingPercentEncodingWithAllowedCharacters:[NSMutableCharacterSet URLQueryAllowedCharacterSet]];
    NetworkManager *manager = [NetworkManager sharedManager];
    NSString *url = [NetworkManager URLStringWithPath:[NSString stringWithFormat:@"/search?keywords=%@&type=1000&limit=%ld", encodedKeyword, (long)limit]];
    [manager GET:url parameters:nil headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id _Nullable responseObject) {
        NSArray *playlists= responseObject[@"result"][@"playlists"];
        NSMutableArray *playlistIDs = [NSMutableArray array];
        for (NSDictionary *playlist in playlists) {
            NSNumber *playlistID = playlist[@"id"];
            [playlistIDs addObject:playlistID];
        }
        completion(playlistIDs, nil);
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        completion(nil, error);
    }];
}

- (void)generateRandomPlaylistsWithKeyword:(NSString *)keyword randomCount:(NSInteger)count completion:(void(^)(NSArray<PlaylistModel *> *playlists, NSError *error))completion {
    [self searchPlaylistsWithKeyword:keyword limit:50 completion:^(NSArray *playlists, NSError *error) {
        if (error) {
            completion(nil, error);
            return;
        }
        
        NSMutableArray *randomPlaylists = [playlists mutableCopy];
        for (NSInteger i = randomPlaylists.count - 1; i > 0; i--) {
            NSInteger j = arc4random_uniform((uint32_t)(i + 1));
            [randomPlaylists exchangeObjectAtIndex:i withObjectAtIndex:j];
        }
        NSArray *selectedPlaylists = [randomPlaylists subarrayWithRange:NSMakeRange(0, randomPlaylists.count)];
        completion(selectedPlaylists, nil);
    }];
}

- (void)getPlaylistDetailWithID:(NSString *)playlistID completion:(void(^)(PlaylistModel *playlist, NSArray<TrackModel *> *tracks, NSError *error))completion {
    if (!playlistID || playlistID.length == 0) {
        NSLog(@"歌单是空的");
        if (completion) {
            completion(nil, nil, nil);
        }
        return;
    }
    
    NetworkManager *manager = [NetworkManager sharedManager];
    NSString *playlistURL = [NetworkManager URLStringWithPath:[NSString stringWithFormat:@"/playlist/detail?id=%@", playlistID]];
    [manager GET:playlistURL parameters:nil headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id _Nullable playlistResponseObject) {
        NSDictionary *playlistDict = playlistResponseObject[@"playlist"];
        if (!playlistDict) {
            completion(nil, nil, nil);
            return;
        }
        PlaylistModel *playlistModel = [[PlaylistModel alloc] init];
        playlistModel.playlistID = @"";
        
        id playlistIDValue = playlistDict[@"id"];
        if ([playlistIDValue isKindOfClass:[NSNumber class]]) {
            playlistModel.playlistID = [playlistIDValue stringValue];
        } else if ([playlistIDValue isKindOfClass:[NSString class]]) {
            playlistModel.playlistID = playlistIDValue;
        } else {
            playlistModel.playlistID = @"";
        }
        
        playlistModel.playlistName = @"";
        if (playlistDict[@"name"] && ![playlistDict[@"name"] isEqual:[NSNull null]]) {
            playlistModel.playlistName = playlistDict[@"name"];
        }
        
        playlistModel.imageURL = @"";
        if (playlistDict[@"coverImgUrl"] && ![playlistDict[@"coverImgUrl"] isEqual:[NSNull null]]) {
            playlistModel.imageURL = playlistDict[@"coverImgUrl"];
        }
        
        playlistModel.playlistDescription = @"";
        if (playlistDict[@"description"] && ![playlistDict[@"description"] isEqual:[NSNull null]]) {
            playlistModel.playlistDescription = playlistDict[@"description"];
        }
        
        NSArray *trackDicts = playlistDict[@"tracks"];
        if (!trackDicts || ![trackDicts isKindOfClass:[NSArray class]] || trackDicts.count == 0) {
            completion(nil, nil, nil);
            return;
        }
        
        NSMutableArray *trackModels = [NSMutableArray array];
        dispatch_group_t group = dispatch_group_create();
        for (NSDictionary *trackDict in trackDicts) {
            dispatch_group_enter(group);
            
            TrackModel *trackModel = [[TrackModel alloc] init];
            trackModel.trackID = @"";
            id trackIDValue = trackDict[@"id"];
            if ([trackIDValue isKindOfClass:[NSNumber class]]) {
                trackModel.trackID = [trackIDValue stringValue];
            } else if ([trackIDValue isKindOfClass:[NSString class]]) {
                trackModel.trackID = trackIDValue;
            } else {
                trackModel.trackID = @"";
            }
            trackModel.trackName = @"";
            if (trackDict[@"name"] && ![trackDict[@"name"] isEqual:[NSNull null]]) {
                trackModel.trackName = trackDict[@"name"];
            }
            trackModel.duration = 0.0;
            if (trackDict[@"dt"] && ![trackDict[@"dt"] isEqual:[NSNull null]]) {
                trackModel.duration = [trackDict[@"dt"] doubleValue] / 1000.0;
            }
            
            NSDictionary *album = trackDict[@"al"];
            if ([album isKindOfClass:[NSDictionary class]]) {
                NSString *picUrl = album[@"picUrl"];
                if ([picUrl isKindOfClass:[NSString class]]) {
                    trackModel.imageURL = [picUrl stringByReplacingOccurrencesOfString:@"http://" withString:@"https://"];
                } else {
                    trackModel.imageURL = @"";
                }
            } else {
                trackModel.imageURL = @"";
            }
            
            NSMutableString *artistStr = [NSMutableString string];
            NSArray *artists = trackDict[@"ar"];
            if ([artists isKindOfClass:[NSArray class]] && artists.count > 0) {
                for (NSDictionary *artist in artists) {
                    NSString *artistName = @"";
                    if (artist[@"name"] && ![artist[@"name"] isEqual:[NSNull null]]) {
                        artistName = artist[@"name"];
                    }
                    if (artistName.length > 0) {
                        [artistStr appendFormat:@"%@/", artistName];
                    }
                }
                if (artistStr.length > 0) {
                    artistStr = [NSMutableString stringWithString:[artistStr substringToIndex:artistStr.length - 1]];
                }
            }
            if (artistStr.length > 0) {
                trackModel.artist = artistStr;
            } else {
                trackModel.artist = @"未知歌手";
            }
            
            [self getTrackPlayURLWithID:trackModel.trackID completion:^(NSString *playURL, NSError *error) {
                if ([playURL isKindOfClass:[NSString class]] && playURL.length > 0) {
                    trackModel.playURL = playURL;
                    @synchronized (trackModels) {
                        [trackModels addObject:trackModel];
                    }
                }
                dispatch_group_leave(group);
            }];
        }
        
        dispatch_group_notify(group, dispatch_get_main_queue(), ^{
            completion(playlistModel, trackModels.copy, nil);
        });
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        completion(nil, nil, error);
    }];
}

- (void)getTrackPlayURLWithID:(NSString *)trackID completion:(void(^)(NSString *playURL, NSError *error))completion {
    if (!trackID || trackID.length == 0) {
        completion(nil, nil);
        return;
    }

    NetworkManager *manager = [NetworkManager sharedManager];
    NSString *trackURL = [NetworkManager URLStringWithPath:[NSString stringWithFormat:@"/song/url?id=%@&br=999000", trackID]];
    [manager GET:trackURL parameters:nil headers:nil progress:nil success:^(NSURLSessionDataTask *task, id responseObject) {
        NSInteger code = [responseObject[@"code"] integerValue];
        if (code != 200) {
            completion(nil, nil);
            return;
        }

        NSArray *data = responseObject[@"data"];
        if (![data isKindOfClass:[NSArray class]] || data.count == 0) {
            completion(nil, nil);
            return;
        }
        
        NSString *playURL = data.firstObject[@"url"];
        if ([playURL isKindOfClass:[NSString class]] && playURL.length > 0) {
            completion(playURL, nil);
        } else {
            completion(nil, nil);
        }
        
    } failure:^(NSURLSessionDataTask *task, NSError *error) {
        NSLog(@"请求失败：%@", error.localizedDescription);
        completion(nil, error);
    }];
}

@end
