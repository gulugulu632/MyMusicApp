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
    
    NSString *url = [NetworkManager URLStringWithPath:[NSString stringWithFormat:@"/comment/music?id=%@&limit=%ld&offset=%ld", track.trackID, (long)limit, (long)offset]];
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
            if (![dict isKindOfClass:[NSDictionary class]]) continue;

            CommentModel *model = [[CommentModel alloc] init];

            id commentID = dict[@"commentId"];
            model.commentId = commentID && ![commentID isEqual:[NSNull null]] ? [commentID stringValue] : @"";

            NSString *content = dict[@"content"];
            model.content = [content isKindOfClass:[NSString class]] ? content : @"";

            id time = dict[@"time"];
            model.time = time && ![time isEqual:[NSNull null]] ? [time integerValue] : 0;

            id likedCount = dict[@"likedCount"];
            model.likedCount = likedCount && ![likedCount isEqual:[NSNull null]] ? [likedCount integerValue] : 0;

            id liked = dict[@"liked"];
            model.liked = liked && ![liked isEqual:[NSNull null]] ? [liked boolValue] : NO;

            NSDictionary *userDict = dict[@"user"];
            if ([userDict isKindOfClass:[NSDictionary class]]) {
                NSString *nickname = userDict[@"nickname"];
                if ([nickname isKindOfClass:[NSString class]] && nickname.length > 0) {
                    model.userName = nickname;
                } else {
                    model.userName = @"匿名用户";
                }

                NSString *avatarUrl = userDict[@"avatarUrl"];
                if ([avatarUrl isKindOfClass:[NSString class]] && avatarUrl.length > 0) {
                    model.avatarUrl = [avatarUrl stringByReplacingOccurrencesOfString:@"http://" withString:@"https://"];
                } else {
                    model.avatarUrl = @"";
                }
            } else {
                model.userName = @"匿名用户";
                model.avatarUrl = @"";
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
