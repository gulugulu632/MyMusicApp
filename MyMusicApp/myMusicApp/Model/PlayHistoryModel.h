//
//  PlayHistoryModel.h
//  myMusicApp
//
//  Created by mac on 2026/3/1.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface PlayHistoryModel : NSObject

@property (nonatomic, strong) NSNumber *trackID;
@property (nonatomic, copy) NSString *trackName;
@property (nonatomic, copy) NSString *artist;
@property (nonatomic, copy) NSString *imageURL;
@property (nonatomic, copy) NSString *playURL;      // 网络URL或本地路径
@property (nonatomic, strong) NSDate *playTime;      // 播放时间

+ (instancetype)shared;
- (BOOL)addPlayHistoryWithTrackID:(NSInteger)trackID
                         trackName:(NSString *)trackName
                            artist:(NSString *)artist
                          imageURL:(NSString *)imageURL
                           playURL:(NSString *)playURL;
- (nullable PlayHistoryModel *)getHistory:(NSInteger)trackID;
- (NSArray<PlayHistoryModel *> *)getAllHistory;
- (BOOL)deleteHistory:(NSInteger)trackID;
- (BOOL)deleteAllHistory;
- (NSInteger)getHistoryCount;

@end

NS_ASSUME_NONNULL_END
