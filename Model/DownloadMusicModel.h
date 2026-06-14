//
//  DownloadMusicModel.h
//  myMusicApp
//
//  Created by mac on 2026/3/4.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface DownloadMusicModel : NSObject

@property (nonatomic, strong) NSNumber *trackID;
@property (nonatomic, copy) NSString *trackName;
@property (nonatomic, copy) NSString *artist;
@property (nonatomic, copy) NSString *imageURL;
@property (nonatomic, copy) NSString *playURL;           // 原始网络URL
@property (nonatomic, copy) NSString *localFilePath;     // 本地文件路径 ⭐
@property (nonatomic, strong) NSDate *downloadTime;
@property (nonatomic, assign) BOOL isFavorite;

+ (instancetype)shared;
- (BOOL)addDownloadWithTrackID:(NSInteger)trackID
                      trackName:(NSString *)trackName
                        artist:(NSString *)artist
                      imageURL:(NSString *)imageURL
                       playURL:(NSString *)playURL
                 localFilePath:(NSString *)localFilePath;  // 需要传本地路径
- (BOOL)removeDownload:(NSInteger)trackID;
- (BOOL)isDownloaded:(NSInteger)trackID;
- (nullable DownloadMusicModel *)getDownload:(NSInteger)trackID;
- (NSArray<DownloadMusicModel *> *)getAllDownloads;
- (NSInteger)getDownloadsCount;
- (long long)getTotalDownloadSize;
- (BOOL)updateFavoriteStatus:(NSInteger)trackID isFavorite:(BOOL)isFavorite;

@end

NS_ASSUME_NONNULL_END
