//
//  PlaylistModel.h
//  myMusicApp
//
//  Created by mac on 2025/12/15.
//

#import <Foundation/Foundation.h>
#import "TrackModel.h"

@interface PlaylistModel : NSObject

@property (nonatomic, copy) NSString *playlistID;
@property (nonatomic, copy) NSString *playlistName;
@property (nonatomic, copy) NSString *imageURL;
@property (nonatomic, copy) NSString *playlistDescription;
@property (nonatomic, strong) NSArray<TrackModel *> *trackList;

@end
