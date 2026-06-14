//
//  PlaylistManager.h
//  myMusicApp
//
//  Created by mac on 2025/12/15.
//

#import <Foundation/Foundation.h>
#import "PlaylistModel.h"
#import "TrackModel.h"

@interface PlaylistManager : NSObject

@property (nonatomic, strong) NSArray *apiEndpoints;
@property (nonatomic, assign) NSInteger currentApiIndex;

+ (instancetype)sharedManager;
- (void)searchPlaylistsWithKeyword:(NSString*)keyword limit:(NSInteger)limit completion:(void(^)(NSArray<PlaylistModel *> *playlists, NSError *error))completion;
- (void)generateRandomPlaylistsWithKeyword:(NSString *)keyword randomCount:(NSInteger)count completion:(void(^)(NSArray<PlaylistModel *> *playlistIDs, NSError *error))completion;
- (void)getPlaylistDetailWithID:(NSString *)playlistID completion:(void(^)(PlaylistModel *playlist, NSArray<TrackModel *> *tracks, NSError *error))completion;
- (void)getTrackPlayURLWithID:(NSString *)trackID completion:(void(^)(NSString *playURL, NSError *error))completion;
 
@end
