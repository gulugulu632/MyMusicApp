//
//  PreloadManager.m
//  myMusicApp
//
//  Created by mac on 2026/3/5.
//

#import "PreloadManager.h"
#import "TrackModel.h"
#import "CacheManager.h"
#import <AVFoundation/AVFoundation.h>

@interface PreloadManager ()


@end

@implementation PreloadManager

static PreloadManager *sharedInstance = nil;

+ (instancetype)shared {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[PreloadManager alloc] init];
    });
    return sharedInstance;
}

@end
