//
//  LoginManager.m
//  myMusicApp
//
//  Created by mac on 2026/2/21.
//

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
    
    NSString *url = [NetworkManager URLStringWithPath:@"/register/anonimous"];
    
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

- (void)logout {
    self.isGuestLogin = NO;
    self.isLogin = NO;

    NSHTTPCookieStorage *cookieStorage = NSHTTPCookieStorage.sharedHTTPCookieStorage;
    for (NSHTTPCookie *cookie in cookieStorage.cookies) {
        [cookieStorage deleteCookie:cookie];
    }

    [[NSNotificationCenter defaultCenter] postNotificationName:@"LogoutSuccessNotification" object:nil];
}

@end
