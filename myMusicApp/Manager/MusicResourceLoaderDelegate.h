//
//  MusicResourceLoaderDelegate.h
//  myMusicApp
//

#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface MusicResourceLoaderDelegate : NSObject <AVAssetResourceLoaderDelegate>

@property (nonatomic, strong, readonly) NSURL *originalURL;
@property (nonatomic, copy, readonly) NSString *trackID;
@property (nonatomic, assign, readonly) BOOL rangeSupported;

- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithTrackID:(NSString *)trackID originalURL:(NSURL *)originalURL NS_DESIGNATED_INITIALIZER;

- (void)prepareWithCompletion:(void(^)(BOOL success, BOOL rangeSupported))completion;
- (void)cancelLoading;

+ (NSURL *)streamingURLWithTrackID:(NSString *)trackID originalURL:(NSURL *)originalURL;

@end

NS_ASSUME_NONNULL_END
