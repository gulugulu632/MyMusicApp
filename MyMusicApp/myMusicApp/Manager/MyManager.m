//
//  MyManager.m
//  myMusicApp
//
//  Created by mac on 2026/2/19.
//

#import "MyManager.h"
#import "NetworkManager.h"

@implementation MyManager

+ (instancetype)sharedManager {
    static MyManager *manager;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        manager = [[MyManager alloc] init];
    });
    return manager;
}

- (void)getAccountInfoWithCompletion:(void(^)(NSDictionary *account, NSError *error))completion {
    NetworkManager *manager = [NetworkManager sharedManager];
    NSString *url = @"https://1393005825-e2qi36343j.ap-guangzhou.tencentscf.com/user/account";
    [manager GET:url parameters:nil headers:nil progress:nil success:^(NSURLSessionDataTask *task, id responseObject) {
        if (completion) {
            completion(responseObject, nil);
        }
    } failure:^(NSURLSessionDataTask *task, NSError *error) {
        if (completion) {
            completion(nil, error);
        }
    }];
}

- (void)getSubCountWithCompletion:(void(^)(NSDictionary *subCount, NSError *error))completion {
    NetworkManager *manager = [NetworkManager sharedManager];
    NSString *url = @"https://1393005825-e2qi36343j.ap-guangzhou.tencentscf.com/user/subcount";
    [manager GET:url parameters:nil headers:nil progress:nil success:^(NSURLSessionDataTask *task, id responseObject) {
        if (completion) {
            completion(responseObject, nil);
        }
    } failure:^(NSURLSessionDataTask *task, NSError *error) {
        if (completion) {
            completion(nil, error);
        }
    }];
}

- (void)getUserLevelWithCompletion:(void(^)(NSDictionary *levelInfo, NSError *error))completion {
    NetworkManager *manager = [NetworkManager sharedManager];
    NSString *url = @"https://1393005825-e2qi36343j.ap-guangzhou.tencentscf.com/user/level";
    [manager GET:url parameters:nil headers:nil progress:nil success:^(NSURLSessionDataTask *task, id responseObject) {
    if (completion) {
        completion(responseObject, nil);
    }
    } failure:^(NSURLSessionDataTask *task, NSError *error) {

        if (completion) {
            completion(nil, error);
        }
    }];
}

@end
