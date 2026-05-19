//
//  SearchManager.m
//  myMusicApp
//
//  Created by mac on 2026/1/22.
//

#import "SearchManager.h"
#import "NetworkManager.h"

@implementation SearchManager

+ (instancetype)sharedManager {
    static SearchManager *manager;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        manager = [[SearchManager alloc] init];
    });
    return manager;
}

- (void)searchMusicWithKeywords:(NSString *)keywords limit:(NSInteger)limit completion:(SearchCompletion)completion {
    if (!keywords || keywords.length == 0) {
        [self cancelCurrentSearch];
        if (completion) {
            completion(@[], nil);
        }
        return;
    }

    [self cancelCurrentSearch];
    
    NetworkManager *manager = [NetworkManager sharedManager];
    NSString *url = [NetworkManager URLStringWithPath:@"/cloudsearch"];
    NSDictionary *parameters = @{@"keywords": keywords, @"limit": @(MAX(limit, 1)), @"type": @1};
    self.currentTask = [manager GET:url parameters:parameters headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id _Nullable responseObject) {
        if (task != self.currentTask) {
            return;
        }
        
        NSDictionary *result = responseObject[@"result"];
        NSArray *songs = nil;
        if ([result isKindOfClass:[NSDictionary class]]) {
            songs = result[@"songs"];
        }
        if (![songs isKindOfClass:[NSArray class]]) {
            songs = @[];
        }

        NSMutableArray *trackModelArr = [NSMutableArray array];
        NSMutableArray *songIDs = [NSMutableArray array];

        for (NSDictionary *songDict in songs) {
            if (![songDict isKindOfClass:[NSDictionary class]]) continue;

            TrackModel *model = [[TrackModel alloc] init];
            id songID = songDict[@"id"];
            model.trackID = songID ? [NSString stringWithFormat:@"%@", songID] : @"";

            NSString *trackName = songDict[@"name"];
            model.trackName = [trackName isKindOfClass:[NSString class]] && trackName.length > 0 ? trackName : @"未知歌曲";

            NSString *artistName = @"未知歌手";
            NSArray *artists = songDict[@"ar"];
            if ([artists isKindOfClass:[NSArray class]] && artists.count > 0) {
                NSDictionary *artistDict = artists.firstObject;
                if ([artistDict isKindOfClass:[NSDictionary class]]) {
                    NSString *name = artistDict[@"name"];
                    if ([name isKindOfClass:[NSString class]] && name.length > 0) {
                        artistName = name;
                    }
                }
            }
            model.artist = artistName;

            NSString *imageURL = @"";
            NSDictionary *album = songDict[@"al"];
            if ([album isKindOfClass:[NSDictionary class]]) {
                NSString *picUrl = album[@"picUrl"];
                if ([picUrl isKindOfClass:[NSString class]] && picUrl.length > 0) {
                    imageURL = [picUrl stringByReplacingOccurrencesOfString:@"http://" withString:@"https://"];
                }
            }
            model.imageURL = imageURL;

            NSLog(@"%@   %@   %@", model.trackName, model.artist, model.imageURL);
            [trackModelArr addObject:model];
            if (model.trackID.length > 0) {
                [songIDs addObject:model.trackID];
            }
        }
        
        if (songIDs.count == 0) {
            self.currentTask = nil;
            if (completion) {
                completion(@[], nil);
            }
            return;
        }

        NSString *ids = [songIDs componentsJoinedByString:@","];
        NSString *playURL = [NetworkManager URLStringWithPath:[NSString stringWithFormat:@"/song/url?id=%@&br=999000", ids]];
        self.currentTask = [manager GET:playURL parameters:nil headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id _Nullable responseObject) {
            if (task != self.currentTask) {
                return;
            }
            
            NSArray *playDataArray = responseObject[@"data"];
            if (![playDataArray isKindOfClass:[NSArray class]]) {
                playDataArray = @[];
            }

            for (NSDictionary *playDict in playDataArray) {
                if (![playDict isKindOfClass:[NSDictionary class]]) continue;

                id songIDObj = playDict[@"id"];
                NSString *songID = songIDObj ? [NSString stringWithFormat:@"%@", songIDObj] : @"";
                NSString *playURLStr = playDict[@"url"];
                if (![playURLStr isKindOfClass:[NSString class]] || playURLStr.length == 0) continue;

                for (TrackModel *model in trackModelArr) {
                    if ([model.trackID isEqualToString:songID]) {
                        model.playURL = playURLStr;
                        break;
                    }
                }
            }
            NSMutableArray *playableTracks = [NSMutableArray array];
            for (TrackModel *model in trackModelArr) {
                if (model.playURL.length > 0) {
                    [playableTracks addObject:model];
                }
            }

            dispatch_async(dispatch_get_main_queue(), ^{
                self.currentTask = nil;
                if (completion) {
                    completion(playableTracks.copy, nil);
                }
            });
        } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
            if (task && task != self.currentTask) {
                return;
            }
            
            dispatch_async(dispatch_get_main_queue(), ^{
                self.currentTask = nil;
                if (completion) {
                    completion(@[], error);
                }
            });
        }];
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        if (task && task != self.currentTask) {
            return;
        }
        
        dispatch_async(dispatch_get_main_queue(), ^{
            self.currentTask = nil;
            if (completion) {
                completion(nil, error);
            }
        });
    }];
}

- (void)cancelCurrentSearch {
    [self.currentTask cancel];
    self.currentTask = nil;
}

@end
