//
//  StreamingAudioCacheManager.m
//  myMusicApp
//

#import "StreamingAudioCacheManager.h"

static NSUInteger const kStreamingAudioChunkSize = 256 * 1024;
static NSString * const kStreamingAudioCacheFolder = @"MusicStreamCache";

@interface StreamingAudioCacheManager ()

@property (nonatomic, copy) NSString *trackID;
@property (nonatomic, strong) NSURL *remoteURL;
@property (nonatomic, assign) unsigned long long contentLength;
@property (nonatomic, copy) NSString *mimeType;
@property (nonatomic, assign) BOOL rangeSupported;
@property (nonatomic, assign) NSUInteger chunkSize;
@property (nonatomic, copy) NSString *cacheDirectory;
@property (nonatomic, copy) NSString *cachePath;
@property (nonatomic, copy) NSString *metaPath;
@property (nonatomic, strong) NSMutableSet<NSNumber *> *downloadedChunks;
@property (nonatomic, strong) dispatch_queue_t cacheQueue;
@property (nonatomic, strong) NSURLSession *session;
@property (nonatomic, strong) NSMutableSet<NSURLSessionTask *> *runningTasks;
@property (nonatomic, assign) BOOL cancelled;

@end

@implementation StreamingAudioCacheManager

- (instancetype)initWithTrackID:(NSString *)trackID remoteURL:(NSURL *)remoteURL {
    self = [super init];
    if (self) {
        _trackID = [trackID copy];
        _remoteURL = remoteURL;
        _chunkSize = kStreamingAudioChunkSize;
        _downloadedChunks = [NSMutableSet set];
        _runningTasks = [NSMutableSet set];
        _cacheQueue = dispatch_queue_create("com.musicplayer.streamcache", DISPATCH_QUEUE_SERIAL);
        NSURLSessionConfiguration *configuration = [NSURLSessionConfiguration defaultSessionConfiguration];
        configuration.timeoutIntervalForRequest = 20.0;
        configuration.timeoutIntervalForResource = 60.0;
        _session = [NSURLSession sessionWithConfiguration:configuration];
        [self setupPaths];
        [self loadMetaIfValid];
    }
    return self;
}

- (void)setupPaths {
    NSString *cachesPath = NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject;
    self.cacheDirectory = [cachesPath stringByAppendingPathComponent:kStreamingAudioCacheFolder];
    NSFileManager *fileManager = NSFileManager.defaultManager;
    if (![fileManager fileExistsAtPath:self.cacheDirectory]) {
        [fileManager createDirectoryAtPath:self.cacheDirectory withIntermediateDirectories:YES attributes:nil error:nil];
    }
    NSString *safeTrackID = self.trackID.length ? self.trackID : [NSString stringWithFormat:@"%lu", (unsigned long)self.remoteURL.absoluteString.hash];
    self.cachePath = [self.cacheDirectory stringByAppendingPathComponent:[NSString stringWithFormat:@"%@.uc", safeTrackID]];
    self.metaPath = [self.cacheDirectory stringByAppendingPathComponent:[NSString stringWithFormat:@"%@.meta.plist", safeTrackID]];
}

- (void)loadMetaIfValid {
    NSDictionary *meta = [NSDictionary dictionaryWithContentsOfFile:self.metaPath];
    if (![meta isKindOfClass:NSDictionary.class]) {
        return;
    }
    NSString *originalURL = meta[@"originalURL"];
    if (originalURL.length > 0 && ![originalURL isEqualToString:self.remoteURL.absoluteString]) {
        [NSFileManager.defaultManager removeItemAtPath:self.cachePath error:nil];
        [NSFileManager.defaultManager removeItemAtPath:self.metaPath error:nil];
        return;
    }
    unsigned long long contentLength = [meta[@"contentLength"] unsignedLongLongValue];
    NSUInteger chunkSize = [meta[@"chunkSize"] unsignedIntegerValue];
    if (contentLength == 0 || chunkSize == 0 || ![self cacheFileMatchesContentLength:contentLength]) {
        [NSFileManager.defaultManager removeItemAtPath:self.cachePath error:nil];
        [NSFileManager.defaultManager removeItemAtPath:self.metaPath error:nil];
        return;
    }

    self.contentLength = contentLength;
    self.mimeType = meta[@"mimeType"] ?: @"audio/mpeg";
    self.chunkSize = chunkSize;
    self.rangeSupported = YES;
    NSArray *chunks = meta[@"downloadedChunks"];
    if ([chunks isKindOfClass:NSArray.class]) {
        NSUInteger chunkCount = [self totalChunkCountForContentLength:self.contentLength chunkSize:self.chunkSize];
        for (NSNumber *chunk in chunks) {
            if ([chunk isKindOfClass:NSNumber.class] && chunk.unsignedIntegerValue < chunkCount) {
                [self.downloadedChunks addObject:chunk];
            }
        }
    }
    if ([meta[@"isComplete"] boolValue] && ![self hasAllChunksForContentLength:self.contentLength chunkSize:self.chunkSize]) {
        [NSFileManager.defaultManager removeItemAtPath:self.cachePath error:nil];
        [NSFileManager.defaultManager removeItemAtPath:self.metaPath error:nil];
        [self.downloadedChunks removeAllObjects];
        self.contentLength = 0;
        self.rangeSupported = NO;
    }
}

- (void)prepareWithCompletion:(StreamingAudioPrepareCompletion)completion {
    dispatch_async(self.cacheQueue, ^{
        self.cancelled = NO;
        if (self.contentLength > 0 && self.rangeSupported) {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (completion) completion(YES, YES, nil);
            });
            return;
        }
        [self probeRemoteFileWithCompletion:completion];
    });
}

- (void)probeRemoteFileWithCompletion:(StreamingAudioPrepareCompletion)completion {
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:self.remoteURL];
    request.HTTPMethod = @"GET";
    [request setValue:@"bytes=0-1" forHTTPHeaderField:@"Range"];

    dispatch_semaphore_t semaphore = dispatch_semaphore_create(0);
    __block NSHTTPURLResponse *httpResponse = nil;
    __block NSError *requestError = nil;

    NSURLSessionDataTask *task = [self.session dataTaskWithRequest:request completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if ([response isKindOfClass:NSHTTPURLResponse.class]) {
            httpResponse = (NSHTTPURLResponse *)response;
        }
        requestError = error;
        dispatch_semaphore_signal(semaphore);
    }];
    [self addRunningTask:task];
    [task resume];
    dispatch_semaphore_wait(semaphore, DISPATCH_TIME_FOREVER);
    [self removeRunningTask:task];

    if (self.cancelled) {
        NSError *error = [NSError errorWithDomain:NSURLErrorDomain code:NSURLErrorCancelled userInfo:nil];
        dispatch_async(dispatch_get_main_queue(), ^{
            if (completion) completion(NO, NO, error);
        });
        return;
    }

    if (requestError) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (completion) completion(NO, NO, requestError);
        });
        return;
    }

    if (httpResponse.statusCode != 206) {
        self.rangeSupported = NO;
        dispatch_async(dispatch_get_main_queue(), ^{
            if (completion) completion(NO, NO, nil);
        });
        return;
    }

    NSString *contentRange = httpResponse.allHeaderFields[@"Content-Range"] ?: httpResponse.allHeaderFields[@"content-range"];
    unsigned long long length = [self contentLengthFromContentRange:contentRange];
    if (length == 0) {
        NSString *contentLengthHeader = httpResponse.allHeaderFields[@"Content-Length"] ?: httpResponse.allHeaderFields[@"content-length"];
        length = contentLengthHeader.longLongValue;
    }

    if (length == 0) {
        self.rangeSupported = NO;
        dispatch_async(dispatch_get_main_queue(), ^{
            if (completion) completion(NO, NO, nil);
        });
        return;
    }

    self.contentLength = length;
    self.mimeType = httpResponse.MIMEType ?: @"audio/mpeg";
    self.rangeSupported = YES;
    if (![NSFileManager.defaultManager fileExistsAtPath:self.cachePath]) {
        [NSFileManager.defaultManager createFileAtPath:self.cachePath contents:nil attributes:nil];
    }
    [self saveMeta];

    dispatch_async(dispatch_get_main_queue(), ^{
        if (completion) completion(YES, YES, nil);
    });
}

- (unsigned long long)contentLengthFromContentRange:(NSString *)contentRange {
    if (contentRange.length == 0) {
        return 0;
    }
    NSArray<NSString *> *components = [contentRange componentsSeparatedByString:@"/"];
    if (components.count < 2) {
        return 0;
    }
    NSString *lengthString = components.lastObject;
    if ([lengthString isEqualToString:@"*"]) {
        return 0;
    }
    return strtoull(lengthString.UTF8String, NULL, 10);
}

- (NSUInteger)totalChunkCountForContentLength:(unsigned long long)contentLength chunkSize:(NSUInteger)chunkSize {
    if (contentLength == 0 || chunkSize == 0) {
        return 0;
    }
    return (NSUInteger)((contentLength + chunkSize - 1) / chunkSize);
}

- (BOOL)cacheFileMatchesContentLength:(unsigned long long)contentLength {
    NSDictionary *attributes = [NSFileManager.defaultManager attributesOfItemAtPath:self.cachePath error:nil];
    NSNumber *fileSize = attributes[NSFileSize];
    return fileSize && fileSize.unsignedLongLongValue == contentLength;
}

- (BOOL)hasAllChunksForContentLength:(unsigned long long)contentLength chunkSize:(NSUInteger)chunkSize {
    NSUInteger chunkCount = [self totalChunkCountForContentLength:contentLength chunkSize:chunkSize];
    for (NSUInteger chunkIndex = 0; chunkIndex < chunkCount; chunkIndex++) {
        if (![self.downloadedChunks containsObject:@(chunkIndex)]) {
            return NO;
        }
    }
    return chunkCount > 0;
}

- (void)dataForOffset:(unsigned long long)offset length:(NSUInteger)length completion:(StreamingAudioDataCompletion)completion {
    dispatch_async(self.cacheQueue, ^{
        if (self.cancelled) {
            NSError *error = [NSError errorWithDomain:NSURLErrorDomain code:NSURLErrorCancelled userInfo:nil];
            dispatch_async(dispatch_get_main_queue(), ^{
                if (completion) completion(nil, error);
            });
            return;
        }

        if (!self.rangeSupported || self.contentLength == 0) {
            [self probeRemoteFileWithCompletion:nil];
        }

        if (!self.rangeSupported || self.contentLength == 0 || offset >= self.contentLength) {
            NSError *error = [NSError errorWithDomain:@"com.musicplayer.streamcache" code:-1 userInfo:@{NSLocalizedDescriptionKey: @"音频不支持分段缓存"}];
            dispatch_async(dispatch_get_main_queue(), ^{
                if (completion) completion(nil, error);
            });
            return;
        }

        NSUInteger clippedLength = (NSUInteger)MIN((unsigned long long)length, self.contentLength - offset);
        if (![self ensureChunksForOffset:offset length:clippedLength]) {
            NSError *error = [NSError errorWithDomain:@"com.musicplayer.streamcache" code:-2 userInfo:@{NSLocalizedDescriptionKey: @"音频分片下载失败"}];
            dispatch_async(dispatch_get_main_queue(), ^{
                if (completion) completion(nil, error);
            });
            return;
        }

        NSData *data = [self readDataAtOffset:offset length:clippedLength];
        if (data.length != clippedLength) {
            NSError *error = [NSError errorWithDomain:@"com.musicplayer.streamcache" code:-3 userInfo:@{NSLocalizedDescriptionKey: @"音频缓存读取失败"}];
            dispatch_async(dispatch_get_main_queue(), ^{
                if (completion) completion(nil, error);
            });
            return;
        }

        dispatch_async(dispatch_get_main_queue(), ^{
            if (completion) completion(data, nil);
        });

        [self prefetchChunksAfterOffset:offset + clippedLength];
    });
}

- (BOOL)ensureChunksForOffset:(unsigned long long)offset length:(NSUInteger)length {
    if (length == 0) {
        return YES;
    }
    unsigned long long endOffset = offset + length - 1;
    NSUInteger firstChunk = (NSUInteger)(offset / self.chunkSize);
    NSUInteger lastChunk = (NSUInteger)(endOffset / self.chunkSize);
    for (NSUInteger chunkIndex = firstChunk; chunkIndex <= lastChunk; chunkIndex++) {
        if (![self.downloadedChunks containsObject:@(chunkIndex)]) {
            if (![self downloadChunkAtIndex:chunkIndex]) {
                return NO;
            }
        }
    }
    return YES;
}

- (BOOL)downloadChunkAtIndex:(NSUInteger)chunkIndex {
    if (self.cancelled || self.contentLength == 0) {
        return NO;
    }

    unsigned long long start = (unsigned long long)chunkIndex * self.chunkSize;
    if (start >= self.contentLength) {
        return YES;
    }
    unsigned long long end = MIN(start + self.chunkSize - 1, self.contentLength - 1);

    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:self.remoteURL];
    request.HTTPMethod = @"GET";
    [request setValue:[NSString stringWithFormat:@"bytes=%llu-%llu", start, end] forHTTPHeaderField:@"Range"];

    dispatch_semaphore_t semaphore = dispatch_semaphore_create(0);
    __block NSData *responseData = nil;
    __block NSHTTPURLResponse *httpResponse = nil;
    __block NSError *requestError = nil;

    NSURLSessionDataTask *task = [self.session dataTaskWithRequest:request completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        responseData = data;
        if ([response isKindOfClass:NSHTTPURLResponse.class]) {
            httpResponse = (NSHTTPURLResponse *)response;
        }
        requestError = error;
        dispatch_semaphore_signal(semaphore);
    }];

    [self addRunningTask:task];
    [task resume];
    dispatch_semaphore_wait(semaphore, DISPATCH_TIME_FOREVER);
    [self removeRunningTask:task];

    if (self.cancelled || requestError || httpResponse.statusCode != 206 || responseData.length == 0) {
        return NO;
    }

    if (![NSFileManager.defaultManager fileExistsAtPath:self.cachePath]) {
        [NSFileManager.defaultManager createFileAtPath:self.cachePath contents:nil attributes:nil];
    }

    NSFileHandle *fileHandle = [NSFileHandle fileHandleForWritingAtPath:self.cachePath];
    if (!fileHandle) {
        return NO;
    }
    @try {
        [fileHandle seekToFileOffset:start];
        [fileHandle writeData:responseData];
        [fileHandle closeFile];
    } @catch (NSException *exception) {
        [fileHandle closeFile];
        return NO;
    }

    [self.downloadedChunks addObject:@(chunkIndex)];
    [self saveMeta];
    return YES;
}

- (NSData *)readDataAtOffset:(unsigned long long)offset length:(NSUInteger)length {
    NSFileHandle *fileHandle = [NSFileHandle fileHandleForReadingAtPath:self.cachePath];
    if (!fileHandle) {
        return nil;
    }
    NSData *data = nil;
    @try {
        [fileHandle seekToFileOffset:offset];
        data = [fileHandle readDataOfLength:length];
        [fileHandle closeFile];
    } @catch (NSException *exception) {
        [fileHandle closeFile];
        return nil;
    }
    return data;
}

- (void)prefetchChunksAfterOffset:(unsigned long long)offset {
    if (self.cancelled || !self.rangeSupported || self.contentLength == 0 || offset >= self.contentLength) {
        return;
    }
    NSUInteger firstChunk = (NSUInteger)(offset / self.chunkSize);
    for (NSUInteger i = firstChunk; i < firstChunk + 2; i++) {
        if ((unsigned long long)i * self.chunkSize >= self.contentLength) {
            break;
        }
        if (![self.downloadedChunks containsObject:@(i)]) {
            [self downloadChunkAtIndex:i];
        }
    }
}

- (void)cancelAllRequests {
    dispatch_async(self.cacheQueue, ^{
        self.cancelled = YES;
        for (NSURLSessionTask *task in self.runningTasks.allObjects) {
            [task cancel];
        }
        [self.runningTasks removeAllObjects];
    });
}

- (void)addRunningTask:(NSURLSessionTask *)task {
    if (!task) return;
    @synchronized (self.runningTasks) {
        [self.runningTasks addObject:task];
    }
}

- (void)removeRunningTask:(NSURLSessionTask *)task {
    if (!task) return;
    @synchronized (self.runningTasks) {
        [self.runningTasks removeObject:task];
    }
}

- (void)saveMeta {
    BOOL isComplete = [self hasAllChunksForContentLength:self.contentLength chunkSize:self.chunkSize] && [self cacheFileMatchesContentLength:self.contentLength];
    NSDictionary *meta = @{
        @"trackID": self.trackID ?: @"",
        @"originalURL": self.remoteURL.absoluteString ?: @"",
        @"contentLength": @(self.contentLength),
        @"mimeType": self.mimeType ?: @"audio/mpeg",
        @"chunkSize": @(self.chunkSize),
        @"downloadedChunks": self.downloadedChunks.allObjects,
        @"isComplete": @(isComplete),
        @"lastAccessTime": [NSDate date]
    };
    [meta writeToFile:self.metaPath atomically:YES];
}

+ (nullable NSString *)streamCachePathForTrackID:(NSString *)trackID {
    if (trackID.length == 0) {
        return nil;
    }
    NSString *directory = [self streamCacheDirectory];
    NSString *metaPath = [directory stringByAppendingPathComponent:[NSString stringWithFormat:@"%@.meta.plist", trackID]];
    NSDictionary *meta = [NSDictionary dictionaryWithContentsOfFile:metaPath];
    if (![meta isKindOfClass:NSDictionary.class] || ![meta[@"isComplete"] boolValue]) {
        return nil;
    }

    unsigned long long contentLength = [meta[@"contentLength"] unsignedLongLongValue];
    NSUInteger chunkSize = [meta[@"chunkSize"] unsignedIntegerValue];
    NSArray *chunks = meta[@"downloadedChunks"];
    if (contentLength == 0 || chunkSize == 0 || ![chunks isKindOfClass:NSArray.class]) {
        return nil;
    }

    NSUInteger chunkCount = (NSUInteger)((contentLength + chunkSize - 1) / chunkSize);
    NSMutableSet<NSNumber *> *chunkSet = [NSMutableSet setWithCapacity:chunks.count];
    for (NSNumber *chunk in chunks) {
        if ([chunk isKindOfClass:NSNumber.class]) {
            [chunkSet addObject:chunk];
        }
    }
    for (NSUInteger chunkIndex = 0; chunkIndex < chunkCount; chunkIndex++) {
        if (![chunkSet containsObject:@(chunkIndex)]) {
            return nil;
        }
    }

    NSString *cachePath = [directory stringByAppendingPathComponent:[NSString stringWithFormat:@"%@.uc", trackID]];
    NSDictionary *attributes = [NSFileManager.defaultManager attributesOfItemAtPath:cachePath error:nil];
    NSNumber *fileSize = attributes[NSFileSize];
    if (!fileSize || fileSize.unsignedLongLongValue != contentLength) {
        return nil;
    }
    return cachePath;
}

+ (BOOL)isStreamCacheCompleteForTrackID:(NSString *)trackID {
    return [self streamCachePathForTrackID:trackID] != nil;
}

+ (void)cleanAllStreamCaches {
    NSString *directory = [self streamCacheDirectory];
    [NSFileManager.defaultManager removeItemAtPath:directory error:nil];
    [NSFileManager.defaultManager createDirectoryAtPath:directory withIntermediateDirectories:YES attributes:nil error:nil];
}

+ (NSString *)streamCacheDirectory {
    NSString *cachesPath = NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject;
    return [cachesPath stringByAppendingPathComponent:kStreamingAudioCacheFolder];
}

- (void)dealloc {
    [self cancelAllRequests];
    [self.session invalidateAndCancel];
}

@end
