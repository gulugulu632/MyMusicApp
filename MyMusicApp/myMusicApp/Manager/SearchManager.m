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
        return;
    }
    NetworkManager *manager = [NetworkManager sharedManager];
    NSString *url = @"https://1393005825-e2qi36343j.ap-guangzhou.tencentscf.com/cloudsearch";
    //NSString *url = @"http://localhost:3000/cloudsearch";
    NSDictionary *parameters = @{@"keywords": keywords, @"limit": @20, @"type": @1};
    [manager GET:url parameters:parameters headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id _Nullable responseObject) {
        NSArray *songs = responseObject[@"result"][@"songs"];
        NSMutableArray *trackModelArr = [NSMutableArray array];
        NSMutableArray *songIDs = [NSMutableArray array];
        
        for (NSDictionary *songDict in songs) {
            TrackModel *model = [[TrackModel alloc] init];
            model.trackID = [NSString stringWithFormat:@"%@", songDict[@"id"]];
            model.trackName = songDict[@"name"];
            model.artist = songDict[@"ar"][0][@"name"];
            NSString *imageURL = songDict[@"al"][@"picUrl"];
            imageURL = [imageURL stringByReplacingOccurrencesOfString:@"http://" withString:@"https://"];
            model.imageURL = imageURL;
            NSLog(@"%@   %@   %@", model.trackName, model.artist, model.imageURL);
            [trackModelArr addObject:model];
            [songIDs addObject:model.trackID];
        }
        
        NSString *playURL = @"https://1393005825-e2qi36343j.ap-guangzhou.tencentscf.com/song/url";
        //NSString *playURL = @"http://localhost:3000/song/url";
        NSDictionary *playParameters = @{@"id": [songIDs componentsJoinedByString:@","]};
        [manager GET:playURL parameters:playParameters headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id _Nullable responseObject) {
            NSArray *playDataArray = responseObject[@"data"];
            for (NSDictionary *playDict in playDataArray) {
                NSString *songID = [NSString stringWithFormat:@"%@", playDict[@"id"]];
                NSString *playURLStr = playDict[@"url"];
                for (TrackModel *model in trackModelArr) {
                    if ([model.trackID isEqualToString:songID]) {
                        model.playURL = playURLStr;
                        break;
                    }
                }
            }
            dispatch_async(dispatch_get_main_queue(), ^{
                if (completion) {
                    completion(trackModelArr, nil);
                }
            });
        } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (completion) {
                    completion(trackModelArr, error);
                }
            });
        }];
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (completion) {
                completion(nil, error);
            }
        });
    }];
}

@end
