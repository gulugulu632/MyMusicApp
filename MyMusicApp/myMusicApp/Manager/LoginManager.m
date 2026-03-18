//
//  LoginManager.m
//  myMusicApp
//
//  Created by mac on 2026/2/21.
//

//#import "LoginManager.h"
//#import "NetworkManager.h"
//#import "UserModel.h"
//
//#define BASE_URL @"https://1393005825-e2qi36343j.ap-guangzhou.tencentscf.com"
//
//@implementation LoginManager
//
//+ (instancetype)sharedManager {
//    static LoginManager *manager;
//    static dispatch_once_t onceToken;
//    dispatch_once(&onceToken, ^{
//        manager = [[LoginManager alloc] init];
//    });
//    return manager;
//}
//
//#pragma mark - 游客登录
//
//- (void)guestLogin:(void (^)(BOOL, NSString *))completion {
//    
//    NSString *url = [BASE_URL stringByAppendingString:@"/register/anonimous"];
//    
//    [[NetworkManager sharedManager] GET:url
//                             parameters:nil
//                                headers:nil
//                               progress:nil
//                                success:^(NSURLSessionDataTask *task, id responseObject) {
//        
//        NSInteger code = [responseObject[@"code"] integerValue];
//        
//        if (code == 200) {
//            
//            NSString *cookie = responseObject[@"cookie"];
//            if (cookie) {
//                [[NSUserDefaults standardUserDefaults] setObject:cookie forKey:@"user_cookie"];
//                [[NSUserDefaults standardUserDefaults] synchronize];
//            }
//            
//            completion(YES, @"游客登录成功");
//            
//        } else {
//            completion(NO, @"游客登录失败");
//        }
//        
//    } failure:^(NSURLSessionDataTask *task, NSError *error) {
//        completion(NO, error.localizedDescription);
//    }];
//}
//
//#pragma mark - 获取用户信息
//
//- (void)getUserInfo:(void (^)(NSDictionary *, NSString *))completion {
//    
//    NSString *cookie = [[NSUserDefaults standardUserDefaults] objectForKey:@"user_cookie"];
//    if (!cookie) {
//        completion(nil, @"未登录");
//        return;
//    }
//    
//    NSString *url = [BASE_URL stringByAppendingString:@"/user/account"];
//    
//    [[NetworkManager sharedManager] GET:url
//                             parameters:@{@"cookie":cookie}
//                                headers:nil
//                               progress:nil
//                                success:^(NSURLSessionDataTask *task, id responseObject) {
//        
//        NSInteger code = [responseObject[@"code"] integerValue];
//        
//        if (code == 200) {
//            completion(responseObject[@"profile"], @"成功");
//        } else {
//            completion(nil, @"获取用户信息失败");
//        }
//        
//    } failure:^(NSURLSessionDataTask *task, NSError *error) {
//        completion(nil, error.localizedDescription);
//    }];
//}
//
//@end

#import "LoginManager.h"
#import "NetworkManager.h"

@interface LoginManager ()

@property(nonatomic, assign) BOOL isGuestLogin;
@property(nonatomic, assign) BOOL isLogin;

@end

@implementation LoginManager

+ (instancetype)sharedManager {
    static LoginManager *manager;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        manager = [[LoginManager alloc] init];
    });
    return manager;
}

- (void)guestLogin:(void(^)(BOOL success, NSString *msg))completion {
    
//    NSString *url = @"https://1393005825-e2qi36343j.ap-guangzhou.tencentscf.com/register/anonimous";
    NSString *url = @"http://localhost:3000/register/anonimous";
    
    [[NetworkManager sharedManager] GET:url
                              parameters:nil
                                 headers:nil
                                progress:nil
                                 success:^(NSURLSessionDataTask *task, id responseObject) {
        
        NSInteger code = [responseObject[@"code"] integerValue];
        
        if (code == 200) {
            self.isGuestLogin = YES;
            self.isLogin = YES;
            
            // 发送登录成功通知
            [[NSNotificationCenter defaultCenter] postNotificationName:@"LoginSuccessNotification" object:nil];
            
            if (completion) completion(YES, @"游客登录成功");
        } else {
            if (completion) completion(NO, @"游客登录失败");
        }
        
    } failure:^(NSURLSessionDataTask *task, NSError *error) {
        if (completion) completion(NO, @"网络错误");
    }];
}

@end
