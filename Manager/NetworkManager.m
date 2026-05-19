//
//  NetworkManager.m
//  myMusicApp
//
//  Created by mac on 2025/12/10.
//

#import "NetworkManager.h"

static NSString * const kTencentCloudBaseURLString = @"https://1393005825-e2qi36343j.ap-guangzhou.tencentscf.com";

@implementation NetworkManager

+ (instancetype _Nullable )sharedManager {
    static NetworkManager *manager;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        manager = [[super allocWithZone:NULL] init];
    });
    return manager;
}

+ (NSString *)baseURLString {
    return kTencentCloudBaseURLString;
}

+ (NSString *)URLStringWithPath:(NSString *)path {
    if (path.length == 0) {
        return kTencentCloudBaseURLString;
    }
    
    if ([path hasPrefix:@"http://"] || [path hasPrefix:@"https://"]) {
        return [self absoluteURLStringForURLString:path] ?: path;
    }
    
    NSString *normalizedPath = [path hasPrefix:@"/"] ? path : [@"/" stringByAppendingString:path];
    return [kTencentCloudBaseURLString stringByAppendingString:normalizedPath];
}

+ (NSString *)absoluteURLStringForURLString:(NSString *)URLString {
    if (URLString.length == 0) {
        return nil;
    }
    
    if ([URLString hasPrefix:@"http://localhost:3000"]) {
        return [URLString stringByReplacingOccurrencesOfString:@"http://localhost:3000"
                                                    withString:kTencentCloudBaseURLString
                                                       options:0
                                                         range:NSMakeRange(0, @"http://localhost:3000".length)];
    }
    
    if ([URLString hasPrefix:@"https://localhost:3000"]) {
        return [URLString stringByReplacingOccurrencesOfString:@"https://localhost:3000"
                                                    withString:kTencentCloudBaseURLString
                                                       options:0
                                                         range:NSMakeRange(0, @"https://localhost:3000".length)];
    }
    
    return URLString;
}

- (instancetype)init {
    if (self = [super init]) {
        self.sessionManager = [AFHTTPSessionManager manager];
        self.sessionManager.requestSerializer = [AFHTTPRequestSerializer serializer];
        self.sessionManager.requestSerializer.timeoutInterval = 15.0;
        self.sessionManager.responseSerializer = [AFJSONResponseSerializer serializer];
        self.sessionManager.responseSerializer.acceptableContentTypes = [NSSet setWithObjects:@"application/json", @"text/plain", @"text/html", nil];
        // 开启Cookie支持
        self.sessionManager.requestSerializer.HTTPShouldHandleCookies = YES;
        [NSHTTPCookieStorage sharedHTTPCookieStorage].cookieAcceptPolicy = NSHTTPCookieAcceptPolicyAlways;
    }
    return self;
}

- (NSURLSessionDataTask *)GET:(NSString*_Nullable)URLString parameters:(nullable id)parameters headers:(nullable NSDictionary<NSString *,NSString *> *)headers progress:(nullable void (^)(NSProgress * _Nonnull))downloadProgress success:(nullable void (^)(NSURLSessionDataTask * _Nonnull, id _Nullable))success failure:(nullable void (^)(NSURLSessionDataTask * _Nullable, NSError * _Nonnull))failure {
    NSString *absoluteURLString = [NetworkManager absoluteURLStringForURLString:URLString];
    if (absoluteURLString.length == 0) {
        if (failure) {
            NSError *error = [NSError errorWithDomain:@"NetworkManagerErrorDomain"
                                                 code:-1
                                             userInfo:@{NSLocalizedDescriptionKey: @"URL不能为空"}];
            dispatch_async(dispatch_get_main_queue(), ^{
                failure(nil, error);
            });
        }
        return nil;
    }
    
    return [self.sessionManager GET:absoluteURLString parameters:parameters headers:headers progress:downloadProgress success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (success) {
                success(task, responseObject);
            }
        });
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (failure) {
                failure(task, error);
            }
        });
    }];
}

@end
