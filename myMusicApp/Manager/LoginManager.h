//
//  LoginManager.h
//  myMusicApp
//
//  Created by mac on 2026/2/21.
//

//#import <Foundation/Foundation.h>
//#import "UserModel.h"
//
//@interface LoginManager : NSObject
//
//+ (instancetype)sharedManager;
//- (void)sendCaptcha:(NSString *)phone
//         completion:(void(^)(BOOL success, NSString *msg))completion;
//
//// 验证码登录
//- (void)loginWithPhone:(NSString *)phone
//               captcha:(NSString *)captcha
//            completion:(void(^)(UserModel *user, NSString *msg))completion;
//
//@end

//#import <Foundation/Foundation.h>
//@class UserModel;
//
//@interface LoginManager : NSObject
//
//+ (instancetype)sharedManager;
//
//// 游客登录
//- (void)guestLogin:(void(^)(BOOL success, NSString *msg))completion;
//
//// 获取当前登录用户信息
//- (void)getUserInfo:(void(^)(NSDictionary *userInfo, NSString *msg))completion;
//
//
//@end
#import <Foundation/Foundation.h>

@interface LoginManager : NSObject

@property(nonatomic, assign, readonly) BOOL isGuestLogin;
@property(nonatomic, assign, readonly) BOOL isLogin;

+ (instancetype)sharedManager;

- (void)guestLogin:(void(^)(BOOL success, NSString *msg))completion;
- (void)logout;

@end
