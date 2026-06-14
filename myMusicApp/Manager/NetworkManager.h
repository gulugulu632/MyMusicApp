//
//  NetworkManager.h
//  myMusicApp
//
//  Created by mac on 2025/12/10.
//

#import <Foundation/Foundation.h>
#import <AFNetworking/AFNetworking.h>

@interface NetworkManager : NSObject

@property (nonatomic, strong) AFHTTPSessionManager * _Nullable sessionManager;

+ (instancetype _Nullable )sharedManager;
+ (NSString *_Nonnull)baseURLString;
+ (NSString *_Nonnull)URLStringWithPath:(NSString *_Nonnull)path;
+ (NSString *_Nullable)absoluteURLStringForURLString:(NSString *_Nullable)URLString;
- (NSURLSessionDataTask *_Nullable)GET:(NSString*_Nullable)URLString parameters:(nullable id)parameters headers:(nullable NSDictionary<NSString *,NSString *> *)headers progress:(nullable void (^)(NSProgress * _Nonnull))downloadProgress success:(nullable void (^)(NSURLSessionDataTask * _Nonnull, id _Nullable))success failure:(nullable void (^)(NSURLSessionDataTask * _Nullable, NSError * _Nonnull))failure;

@end
