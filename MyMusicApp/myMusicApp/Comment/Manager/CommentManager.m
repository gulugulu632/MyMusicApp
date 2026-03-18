//
//  CommentManager.m
//  myMusicApp
//
//  Created by mac on 2026/3/4.
//

#import "CommentManager.h"
#import "CommentModel.h"
#import "TrackModel.h"
#import "NetworkManager.h"

@implementation CommentManager

+ (instancetype)sharedManager {
    static CommentManager *manager;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        manager = [[self alloc] init];
    });
    return manager;
}

- (void)fetchCommentsWithTrack:(TrackModel *)track offset:(NSInteger)offset limit:(NSInteger)limit completion:(void (^)(NSArray<CommentModel *> * _Nullable comments, NSError * _Nullable error))completion {
    if (!track.trackID || track.trackID.length == 0) {
        if (completion) {
            completion(nil, nil);
        }
        return;
    }
    
    NetworkManager *manager = [NetworkManager sharedManager];
    
    NSString *url = [NSString stringWithFormat:@"https://1393005825-e2qi36343j.ap-guangzhou.tencentscf.com/comment/music?id=%@&limit=%ld&offset=%ld", track.trackID, (long)limit, (long)offset];
    [manager GET:url parameters:nil headers:nil progress:nil success:^(NSURLSessionDataTask *task, id responseObject) {
        NSInteger code = [responseObject[@"code"] integerValue];
        if (code != 200) {
            if (completion) {
                completion(nil, nil);
            }
            return;
        }
        
        NSArray *commentsArray = responseObject[@"comments"];
        if (![commentsArray isKindOfClass:[NSArray class]]) {
            if (completion) {
                completion(nil, nil);
            }
            return;
        }
        
        NSMutableArray *models = [NSMutableArray array];
        for (NSDictionary *dict in commentsArray) {
            CommentModel *model = [[CommentModel alloc] init];
            
            model.commentId = [dict[@"commentId"] stringValue];
            if (!dict[@"content"]) {
                model.content = @"";
            } else {
                model.content = dict[@"content"];
            }

            model.time = [dict[@"time"] integerValue];
            model.likedCount = [dict[@"likedCount"] integerValue];
            model.liked = [dict[@"liked"] boolValue];
            
            NSDictionary *userDict = dict[@"user"];
            if ([userDict isKindOfClass:[NSDictionary class]]) {
                if (!userDict[@"nickname"]) {
                    model.userName = @"匿名用户";
                } else {
                    model.userName = dict[@"nickname"];
                }
                
                NSString *avatarUrl = userDict[@"avatarUrl"];
                if ([avatarUrl isKindOfClass:[NSString class]] && avatarUrl.length > 0) {
                    model.avatarUrl = [avatarUrl stringByReplacingOccurrencesOfString:@"http://" withString:@"https://"];
                } else {
                    model.avatarUrl = @"";
                }
            }
            model.isOpen = NO;
            [models addObject:model];
        }
        if (completion) {
            completion(models.copy, nil);
        }
    } failure:^(NSURLSessionDataTask *task, NSError *error) {
        if (completion) {
            completion(nil, error);
        }
    }];
}

@end
