//
//  PlaylistDetailViewController.h
//  myMusicApp
//
//  Created by mac on 2025/12/15.
//

#import "ViewController.h"
#import "PlaylistManager.h"
#import "AlbumManager.h"
#import "ArtistManager.h"
#import "TrackModel.h"

typedef NS_ENUM(NSInteger, DetailType) {
    DetailTypePlaylist = 0,
    DetailTypeAlbum,
    DetailTypeArtist
};

@interface PlaylistDetailViewController : ViewController

@property (nonatomic, assign) DetailType detailType;
@property (nonatomic, copy) NSString *ID;

@property (nonatomic, strong) NSArray<TrackModel *> *tracks;
@property (nonatomic, strong) PlaylistModel *playlistModel;

- (void)loadDataWithType:(DetailType)type ID:(NSString *)ID;

@end
