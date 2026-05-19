//
//  AlbumManager.m
//  myMusicApp
//
//  Created by mac on 2025/12/10.
//

#import "AlbumManager.h"
#import "NetworkManager.h"

@implementation AlbumManager

+ (instancetype)sharedManager {
    static AlbumManager *manager;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        manager = [[AlbumManager alloc] init];
    });
    return manager;
}

- (void)getRandomAlbums:(void(^)(NSArray<AlbumModel *> *albums, NSError *error))completion {
    NetworkManager *manager = [NetworkManager sharedManager];
    NSString *url = [NetworkManager URLStringWithPath:@"/top/artists"];
    NSDictionary *parameters = @{@"limit": @50};
    [manager GET:url parameters:parameters headers:nil progress:nil success:^(NSURLSessionDataTask *task, id responseObject) {
        NSArray *artists = responseObject[@"artists"];
        if (artists.count == 0) {
            completion(nil, nil);
            return;
        }
        
        dispatch_group_t group = dispatch_group_create();
        NSMutableArray *allAlbums = [NSMutableArray array];
        
        NSInteger maxArtistCount = 30;
        if (artists.count < maxArtistCount) {
            maxArtistCount = artists.count;
        }
        
        NSMutableSet *usedIDs = [NSMutableSet set];
        NSMutableArray *selectedArtists = [NSMutableArray array];
        
        while (selectedArtists.count < maxArtistCount) {
            NSDictionary *artist = artists[arc4random_uniform((uint32_t)artists.count)];
            NSNumber *artistID = artist[@"id"];
            
            if (![usedIDs containsObject:artistID]) {
                [usedIDs addObject:artistID];
                [selectedArtists addObject:artist];
            }
        }
        
        for (NSDictionary *artist in selectedArtists) {
            dispatch_group_enter(group);
            
            NSString *albumURL = [NetworkManager URLStringWithPath:@"/artist/album"];
            NSDictionary *albumParams = @{@"id": artist[@"id"], @"limit": @10};
            [manager GET:albumURL parameters:albumParams headers:nil progress:nil success:^(NSURLSessionDataTask *task, id albumResponse) {
                NSArray *albumArr = albumResponse[@"hotAlbums"];
                for (NSDictionary *dict in albumArr) {
                    NSInteger trackCount = [dict[@"size"] integerValue];
                    NSString *picUrl = dict[@"picUrl"];
                    if (trackCount > 0 && picUrl.length > 0) {
                        AlbumModel *model = [[AlbumModel alloc] init];
                        
                        id albumIDObj = dict[@"id"];
                        if ([albumIDObj isKindOfClass:[NSNumber class]]) {
                            model.albumID = [albumIDObj stringValue];
                        } else if ([albumIDObj isKindOfClass:[NSString class]]) {
                            model.albumID = albumIDObj;
                        } else {
                            model.albumID = @"";
                        }
                        
                        model.albumName = dict[@"name"];
                        model.imageURL = picUrl;
                        model.totalTracks = trackCount;
                        NSTimeInterval time = [dict[@"publishTime"] doubleValue] / 1000.0;
                        model.releaseDate = [NSDate dateWithTimeIntervalSince1970:time];
                        
                        if (albumResponse[@"artist"]) {
                            model.artistName = albumResponse[@"artist"][@"name"];
                        } else {
                            model.artistName = artist[@"name"];
                        }
                        @synchronized (allAlbums) {
                            [allAlbums addObject:model];
                        }
                    }
                }
                dispatch_group_leave(group);
            } failure:^(NSURLSessionDataTask *task, NSError *error) {
                dispatch_group_leave(group);
            }];
        }
        dispatch_group_notify(group, dispatch_get_main_queue(), ^{
            completion(allAlbums.copy, nil);
        });
    } failure:^(NSURLSessionDataTask *task, NSError *error) {
        completion(nil, error);
    }];
}

- (void)getAlbumDetailWithID:(NSString *)albumID completion:(void(^)(PlaylistModel *playlist, NSArray<TrackModel *> *tracks, NSError *error))completion {
    if (!albumID) {
        completion(nil, nil, nil);
        return;
    }
    
    NetworkManager *manager = [NetworkManager sharedManager];
    NSString *albumURL = [NetworkManager URLStringWithPath:[NSString stringWithFormat:@"/album?id=%@", albumID]];
    [manager GET:albumURL parameters:nil headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id _Nullable albumResponseObject) {
        NSDictionary *albumDict = albumResponseObject[@"album"];
        NSArray *songs = albumResponseObject[@"songs"];
        if (!albumDict) {
            albumDict = albumResponseObject;
        }
        if (!songs) {
            songs = albumResponseObject[@"tracks"];
        }
        if (!albumDict) {
            completion(nil, nil, nil);
            return;
        }
        
        PlaylistModel *playlistModel = [[PlaylistModel alloc] init];
        
        playlistModel.playlistID = @"";
        id playlistIDValue = albumDict[@"id"];
        if ([playlistIDValue isKindOfClass:[NSNumber class]]) {
            playlistModel.playlistID = [playlistIDValue stringValue];
        } else if ([playlistIDValue isKindOfClass:[NSString class]]) {
            playlistModel.playlistID = playlistIDValue;
        } else {
            playlistModel.playlistID = @"";
        }
        
        playlistModel.playlistName = @"";
        if (albumDict[@"name"] && ![albumDict[@"name"] isEqual:[NSNull null]]) {
            playlistModel.playlistName = albumDict[@"name"];
        }
        
        playlistModel.imageURL = @"";
        NSString *picUrl = albumDict[@"picUrl"];
        if (!picUrl) {
            picUrl = albumDict[@"coverImgUrl"];
        }
        if (picUrl && ![picUrl isEqual:[NSNull null]]) {
            playlistModel.imageURL = [picUrl stringByReplacingOccurrencesOfString:@"http://" withString:@"https://"];
        }
        
        playlistModel.playlistDescription = @"";
        if (albumDict[@"description"] && ![albumDict[@"description"] isEqual:[NSNull null]]) {
            playlistModel.playlistDescription = albumDict[@"description"];
        } else if (albumDict[@"briefDesc"] && ![albumDict[@"briefDesc"] isEqual:[NSNull null]]) {
            playlistModel.playlistDescription = albumDict[@"briefDesc"];
        }
        
        if (!songs || ![songs isKindOfClass:[NSArray class]] || songs.count == 0) {
            completion(playlistModel, @[], nil);
            return;
        }
        
        NSMutableArray *trackModels = [NSMutableArray array];
        dispatch_group_t group = dispatch_group_create();
        
        for (NSDictionary *songDict in songs) {
            dispatch_group_enter(group);
            
            TrackModel *trackModel = [[TrackModel alloc] init];
            
            trackModel.trackID = @"";
            id trackIDValue = songDict[@"id"];
            if ([trackIDValue isKindOfClass:[NSNumber class]]) {
                trackModel.trackID = [trackIDValue stringValue];
            } else if ([trackIDValue isKindOfClass:[NSString class]]) {
                trackModel.trackID = trackIDValue;
            } else {
                trackModel.trackID = @"";
            }
            
            trackModel.trackName = @"";
            if (songDict[@"name"] && ![songDict[@"name"] isEqual:[NSNull null]]) {
                trackModel.trackName = songDict[@"name"];
            }
            
            trackModel.duration = 0.0;
            if (songDict[@"dt"] && ![songDict[@"dt"] isEqual:[NSNull null]]) {
                trackModel.duration = [songDict[@"dt"] doubleValue] / 1000.0;
            }
            
            trackModel.imageURL = playlistModel.imageURL;
            NSDictionary *albumInfo = songDict[@"al"];
            if ([albumInfo isKindOfClass:[NSDictionary class]]) {
                NSString *trackPicUrl = albumInfo[@"picUrl"];
                if ([trackPicUrl isKindOfClass:[NSString class]]) {
                    trackModel.imageURL = [trackPicUrl stringByReplacingOccurrencesOfString:@"http://" withString:@"https://"];
                }
            }
            if (!trackModel.imageURL || trackModel.imageURL.length == 0) {
                NSDictionary *albumDetail = songDict[@"album"];
                if ([albumDetail isKindOfClass:[NSDictionary class]]) {
                    NSString *trackPicUrl = albumDetail[@"picUrl"];
                    if ([trackPicUrl isKindOfClass:[NSString class]]) {
                        trackModel.imageURL = [trackPicUrl stringByReplacingOccurrencesOfString:@"http://" withString:@"https://"];
                    }
                }
            }
            
            NSMutableString *artistStr = [NSMutableString string];
            NSArray *artists = songDict[@"ar"];
            if (!artists) {
                artists = songDict[@"artists"];
            }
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
                NSArray *albumArtists = albumDict[@"artists"];
                if ([albumArtists isKindOfClass:[NSArray class]] && albumArtists.count > 0) {
                    NSString *artistName = albumArtists[0][@"name"];
                    if (artistName.length > 0) {
                        trackModel.artist = artistName;
                    } else {
                        trackModel.artist = @"未知歌手";
                    }
                } else {
                    trackModel.artist = @"未知歌手";
                }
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
