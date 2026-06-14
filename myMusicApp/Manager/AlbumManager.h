//
//  AlbumManager.h
//  myMusicApp
//
//  Created by mac on 2025/12/10.
//

#import <Foundation/Foundation.h>
#import "AlbumModel.h"
#import "PlaylistModel.h"
#import "TrackModel.h"
@interface AlbumManager : NSObject

+ (instancetype)sharedManager;
- (void)getRandomAlbums:(void(^)(NSArray<AlbumModel *> *albums, NSError *error))completion;
- (void)getAlbumDetailWithID:(NSString *)albumID completion:(void(^)(PlaylistModel *playlist, NSArray<TrackModel *> *tracks, NSError *error))completion;
- (void)getTrackPlayURLWithID:(NSString *)trackID completion:(void(^)(NSString *playURL, NSError *error))completion;

@end
