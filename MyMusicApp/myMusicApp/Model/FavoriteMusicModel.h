//
//  FavoriteMusicModel.h
//  myMusicApp
//
//  Created by mac on 2026/3/4.
//

#import <Foundation/Foundation.h>

@interface FavoriteMusicModel : NSObject

@property (nonatomic, strong) NSNumber *trackID;
@property (nonatomic, copy) NSString *trackName;
@property (nonatomic, copy) NSString *artist;
@property (nonatomic, copy) NSString *imageURL;
@property (nonatomic, copy) NSString *playURL;
@property (nonatomic, strong) NSDate *favoriteTime;

+ (instancetype)shared;
- (BOOL)addFavoriteWithTrackID:(NSInteger)trackID trackName:(NSString *)trackName artist:(NSString *)artist imageURL:(NSString *)imageURL playURL:(NSString *)playURL;
- (BOOL)removeFavorite:(NSInteger)trackID;
- (BOOL)isFavorite:(NSInteger)trackID;
- (nullable FavoriteMusicModel *)getFavorite:(NSInteger)trackID;
- (NSArray<FavoriteMusicModel *> *)getAllFavorites;
- (NSInteger)getFavoritesCount;

@end
