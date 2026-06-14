//
//  MusicResourceLoaderDelegate.m
//  myMusicApp
//

#import "MusicResourceLoaderDelegate.h"
#import "StreamingAudioCacheManager.h"

static NSString * const kMusicStreamScheme = @"mymusic-stream";

@interface MusicResourceLoaderDelegate ()

@property (nonatomic, strong) NSURL *originalURL;
@property (nonatomic, copy) NSString *trackID;
@property (nonatomic, strong) StreamingAudioCacheManager *cacheManager;
@property (nonatomic, assign) BOOL rangeSupported;
@property (nonatomic, strong) NSMutableSet<AVAssetResourceLoadingRequest *> *pendingRequests;

@end

@implementation MusicResourceLoaderDelegate

- (instancetype)initWithTrackID:(NSString *)trackID originalURL:(NSURL *)originalURL {
    self = [super init];
    if (self) {
        _trackID = [trackID copy];
        _originalURL = originalURL;
        _cacheManager = [[StreamingAudioCacheManager alloc] initWithTrackID:trackID remoteURL:originalURL];
        _pendingRequests = [NSMutableSet set];
    }
    return self;
}

- (void)prepareWithCompletion:(void(^)(BOOL success, BOOL rangeSupported))completion {
    [self.cacheManager prepareWithCompletion:^(BOOL success, BOOL rangeSupported, NSError * _Nullable error) {
        self.rangeSupported = rangeSupported;
        if (completion) {
            completion(success, rangeSupported);
        }
    }];
}

+ (NSURL *)streamingURLWithTrackID:(NSString *)trackID originalURL:(NSURL *)originalURL {
    NSString *safeTrackID = trackID.length ? trackID : [NSString stringWithFormat:@"%lu", (unsigned long)originalURL.absoluteString.hash];
    NSURLComponents *components = [[NSURLComponents alloc] init];
    components.scheme = kMusicStreamScheme;
    components.host = safeTrackID;
    components.path = @"/audio";
    return components.URL;
}

- (BOOL)resourceLoader:(AVAssetResourceLoader *)resourceLoader shouldWaitForLoadingOfRequestedResource:(AVAssetResourceLoadingRequest *)loadingRequest {
    @synchronized (self.pendingRequests) {
        [self.pendingRequests addObject:loadingRequest];
    }

    AVAssetResourceLoadingContentInformationRequest *contentRequest = loadingRequest.contentInformationRequest;
    if (contentRequest) {
        contentRequest.byteRangeAccessSupported = YES;
        contentRequest.contentType = [self contentTypeForMIMEType:self.cacheManager.mimeType];
        contentRequest.contentLength = (long long)self.cacheManager.contentLength;
    }

    AVAssetResourceLoadingDataRequest *dataRequest = loadingRequest.dataRequest;
    if (!dataRequest) {
        [loadingRequest finishLoading];
        [self removeLoadingRequest:loadingRequest];
        return YES;
    }

    unsigned long long offset = dataRequest.currentOffset != 0 ? (unsigned long long)dataRequest.currentOffset : (unsigned long long)dataRequest.requestedOffset;
    NSUInteger length = (NSUInteger)dataRequest.requestedLength;

    __weak typeof(self) weakSelf = self;
    [self.cacheManager dataForOffset:offset length:length completion:^(NSData * _Nullable data, NSError * _Nullable error) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;

        BOOL stillPending = NO;
        @synchronized (strongSelf.pendingRequests) {
            stillPending = [strongSelf.pendingRequests containsObject:loadingRequest];
        }
        if (!stillPending) {
            return;
        }

        if (data.length > 0) {
            [dataRequest respondWithData:data];
            [loadingRequest finishLoading];
        } else {
            [loadingRequest finishLoadingWithError:error ?: [NSError errorWithDomain:@"com.musicplayer.loader" code:-1 userInfo:nil]];
        }
        [strongSelf removeLoadingRequest:loadingRequest];
    }];

    return YES;
}

- (void)resourceLoader:(AVAssetResourceLoader *)resourceLoader didCancelLoadingRequest:(AVAssetResourceLoadingRequest *)loadingRequest {
    [self removeLoadingRequest:loadingRequest];
}

- (void)removeLoadingRequest:(AVAssetResourceLoadingRequest *)loadingRequest {
    @synchronized (self.pendingRequests) {
        [self.pendingRequests removeObject:loadingRequest];
    }
}

- (NSString *)contentTypeForMIMEType:(NSString *)MIMEType {
    NSString *type = MIMEType.lowercaseString;
    if ([type isEqualToString:@"audio/mpeg"] || [type isEqualToString:@"audio/mp3"]) {
        return AVFileTypeMPEGLayer3;
    }
    if ([type isEqualToString:@"audio/mp4"] || [type isEqualToString:@"audio/aac"] || [type isEqualToString:@"audio/x-m4a"]) {
        return AVFileTypeMPEG4;
    }
    return AVFileTypeMPEGLayer3;
}

- (void)cancelLoading {
    @synchronized (self.pendingRequests) {
        for (AVAssetResourceLoadingRequest *request in self.pendingRequests.allObjects) {
            [request finishLoadingWithError:[NSError errorWithDomain:NSURLErrorDomain code:NSURLErrorCancelled userInfo:nil]];
        }
        [self.pendingRequests removeAllObjects];
    }
    [self.cacheManager cancelAllRequests];
}

- (void)dealloc {
    [self cancelLoading];
}

@end
