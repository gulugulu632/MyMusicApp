//
//  ArtistManager.m
//  myMusicApp
//
//  Created by mac on 2025/12/12.
//

#import "ArtistManager.h"
#import "NetworkManager.h"

@implementation ArtistManager

+ (instancetype)sharedManager {
    static ArtistManager *manager;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        manager = [[ArtistManager alloc] init];
    });
    return manager;
}

- (void)getArtistsWithLimit:(NSInteger)limit completion:(void(^)(NSArray<ArtistModel *> *artists, NSError *error))completion {
    NetworkManager *manager = [NetworkManager sharedManager];
    NSString *url = [NetworkManager URLStringWithPath:@"/artist/list"];
    NSDictionary *parameters = @{@"limit": @20, @"type": @1, @"area": @96};
    [manager GET:url parameters:parameters headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id _Nullable responseObject) {
        NSArray *artists = responseObject[@"artists"];
        if (![artists isKindOfClass:[NSArray class]] || artists.count == 0) {
            if (completion) {
                completion(@[], nil);
            }
            return;
        }
        
        NSMutableArray *selectedArtists = [NSMutableArray array];
        NSMutableSet *usedIDs = [NSMutableSet set];
        NSMutableArray *artistModelArr = [NSMutableArray array];
        NSInteger targetCount = MIN(15, artists.count);
        
        while (selectedArtists.count < targetCount) {
            NSDictionary *randomArtist = artists[arc4random_uniform((uint32_t)artists.count)];
            id artistIDValue = randomArtist[@"id"];
            NSString *artistID = [artistIDValue isKindOfClass:[NSNumber class]] ? [artistIDValue stringValue] : artistIDValue;
            
            if (artistID.length > 0 && ![usedIDs containsObject:artistID]) {
                [usedIDs addObject:artistID];
                [selectedArtists addObject:randomArtist];
                
                ArtistModel *model = [[ArtistModel alloc] init];
                model.artistID = artistID;
                model.artistName = randomArtist[@"name"];
                NSString *imageURL = randomArtist[@"picUrl"];
                imageURL = [imageURL stringByReplacingOccurrencesOfString:@"http://" withString:@"https://"];
                model.imageURL = imageURL;
                model.albumSize = [randomArtist[@"albumSize"] integerValue];
                
                [artistModelArr addObject:model];
            }
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            if (completion) {
                completion(artistModelArr, nil);
            }
        });
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        if (completion) {
            completion(nil, error);
        }
    }];
}

- (void)getArtistTopSongsWithID:(NSString *)artistID completion:(void(^)(PlaylistModel *playlist, NSArray<TrackModel *> *tracks, NSError *error))completion {
    if (!artistID || artistID.length == 0) {
        if (completion) {
            completion(nil, nil, nil);
        }
        return;
    }
    
    NetworkManager *manager = [NetworkManager sharedManager];
    NSString *url = [NetworkManager URLStringWithPath:[NSString stringWithFormat:@"/artist/top/song?id=%@", artistID]];
    [manager GET:url parameters:nil headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id _Nullable responseObject) {
        
        NSArray *songs = responseObject[@"songs"];
        if (!songs || ![songs isKindOfClass:[NSArray class]] || songs.count == 0) {
            completion(nil, nil, nil);
            return;
        }
        
        PlaylistModel *playlistModel = [[PlaylistModel alloc] init];
        playlistModel.playlistID = @"hot_songs";
        
        playlistModel.playlistName = @"";
        if (responseObject[@"name"] && ![responseObject[@"name"] isEqual:[NSNull null]]) {
            playlistModel.playlistName = responseObject[@"name"];
        } else {
            playlistModel.playlistName = @"热门歌曲";
        }
        
        playlistModel.imageURL = @"";
        if (songs.count > 0) {
            NSDictionary *firstSong = songs[0];
            NSDictionary *album = firstSong[@"al"];
            if ([album isKindOfClass:[NSDictionary class]]) {
                NSString *picUrl = album[@"picUrl"];
                if ([picUrl isKindOfClass:[NSString class]]) {
                    playlistModel.imageURL = [picUrl stringByReplacingOccurrencesOfString:@"http://" withString:@"https://"];
                }
            }
        }
        
        playlistModel.playlistDescription = @"";
        if (responseObject[@"description"] && ![responseObject[@"description"] isEqual:[NSNull null]]) {
            playlistModel.playlistDescription = responseObject[@"description"];
        }
        
        NSMutableArray *trackModels = [NSMutableArray array];
        dispatch_group_t group = dispatch_group_create();
        for (NSDictionary *song in songs) {
            dispatch_group_enter(group);
            TrackModel *model = [[TrackModel alloc] init];
            model.trackID = @"";
            id trackIDValue = song[@"id"];
            if ([trackIDValue isKindOfClass:[NSNumber class]]) {
                model.trackID = [trackIDValue stringValue];
            } else if ([trackIDValue isKindOfClass:[NSString class]]) {
                model.trackID = trackIDValue;
            } else {
                model.trackID = @"";
            }
            
            model.trackName = @"";
            if (song[@"name"] && ![song[@"name"] isEqual:[NSNull null]]) {
                model.trackName = song[@"name"];
            }
            
            model.duration = 0.0;
            if (song[@"dt"] && ![song[@"dt"] isEqual:[NSNull null]]) {
                model.duration = [song[@"dt"] doubleValue] / 1000.0;
            }
            
            model.imageURL = @"";
            NSDictionary *album = song[@"al"];
            if ([album isKindOfClass:[NSDictionary class]]) {
                NSString *picUrl = album[@"picUrl"];
                if ([picUrl isKindOfClass:[NSString class]]) {
                    model.imageURL = [picUrl stringByReplacingOccurrencesOfString:@"http://" withString:@"https://"];
                }
            }
            if (model.imageURL.length == 0) {
                model.imageURL = playlistModel.imageURL;
            }
            
            NSMutableString *artistStr = [NSMutableString string];
            NSArray *artists = song[@"ar"];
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
                    model.artist = [artistStr substringToIndex:artistStr.length - 1];
                }
            } else {
                model.artist = @"未知歌手";
            }
            
            [self getTrackPlayURLWithID:model.trackID completion:^(NSString *playURL, NSError *error) {
                if ([playURL isKindOfClass:[NSString class]] && playURL.length > 0) {
                    model.playURL = playURL;
                    @synchronized (trackModels) {
                        [trackModels addObject:model];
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
