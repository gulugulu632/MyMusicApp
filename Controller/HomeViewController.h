//
//  HomeViewController.h
//  myMusicApp
//
//  Created by mac on 2025/12/10.
//

#import "ViewController.h"
#import "AlbumManager.h"
#import "PlaylistManager.h"
#import "ArtistManager.h"

@interface HomeViewController : ViewController

@property (nonatomic, strong) AlbumManager *albumManager;
@property (nonatomic, strong) NSArray<AlbumModel*> *albums;
@property (nonatomic, strong) NSArray<NSArray<AlbumModel*>*> *albumGroups;

@property (nonatomic, strong) PlaylistManager *playlistManager;
@property (nonatomic, strong) NSArray<PlaylistModel*> *playlists;
@property (nonatomic, strong) NSArray<NSArray<PlaylistModel*>*> *playlistGroups;

@property (nonatomic, strong) ArtistManager *artistManager;
@property (nonatomic, strong) NSArray<ArtistModel*> *artists;
@property (nonatomic, strong) NSArray<NSArray<ArtistModel*>*> *artistGroups;

@end
