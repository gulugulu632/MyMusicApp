//
//  ArtistManager.h
//  myMusicApp
//
//  Created by mac on 2025/12/12.
//

#import <Foundation/Foundation.h>
#import "PlaylistModel.h"
#import "ArtistModel.h"

@interface ArtistManager : NSObject

+ (instancetype)sharedManager;
- (void)getArtistsWithLimit:(NSInteger)limit completion:(void(^)(NSArray<ArtistModel *> *artists, NSError *error))completion;
- (void)getArtistTopSongsWithID:(NSString *)artistID completion:(void(^)(PlaylistModel *playlist, NSArray<TrackModel *> *tracks, NSError *error))completion;
- (void)getTrackPlayURLWithID:(NSString *)trackID completion:(void(^)(NSString *playURL, NSError *error))completion;

@end
