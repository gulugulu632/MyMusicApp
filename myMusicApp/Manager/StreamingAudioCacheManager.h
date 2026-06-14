//
//  StreamingAudioCacheManager.h
//  myMusicApp
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef void(^StreamingAudioPrepareCompletion)(BOOL success, BOOL rangeSupported, NSError * _Nullable error);
typedef void(^StreamingAudioDataCompletion)(NSData * _Nullable data, NSError * _Nullable error);

@interface StreamingAudioCacheManager : NSObject

@property (nonatomic, copy, readonly) NSString *trackID;
@property (nonatomic, strong, readonly) NSURL *remoteURL;
@property (nonatomic, assign, readonly) unsigned long long contentLength;
@property (nonatomic, copy, readonly) NSString *mimeType;
@property (nonatomic, assign, readonly) BOOL rangeSupported;
@property (nonatomic, assign, readonly) NSUInteger chunkSize;

- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithTrackID:(NSString *)trackID remoteURL:(NSURL *)remoteURL NS_DESIGNATED_INITIALIZER;

- (void)prepareWithCompletion:(StreamingAudioPrepareCompletion)completion;
- (void)dataForOffset:(unsigned long long)offset length:(NSUInteger)length completion:(StreamingAudioDataCompletion)completion;
- (void)cancelAllRequests;

+ (nullable NSString *)streamCachePathForTrackID:(NSString *)trackID;
+ (BOOL)isStreamCacheCompleteForTrackID:(NSString *)trackID;
+ (void)cleanAllStreamCaches;

@end

NS_ASSUME_NONNULL_END
