//
//  SearchViewController.h
//  myMusicApp
//
//  Created by mac on 2025/12/10.
//

#import "ViewController.h"
#import "PlaylistManager.h"
#import "SearchManager.h"
#import "PlaylistModel.h"
#import "TrackModel.h"

@interface SearchViewController : ViewController

@property (nonatomic, strong) NSArray<PlaylistModel *> *playlists;
@property (nonatomic, strong) NSArray<TrackModel *> *resultTracks;
@property (nonatomic, strong) SearchManager *searchManager;
@property (nonatomic, strong) NSTimer *searchDebounceTimer;
@property (nonatomic, strong) NSURLSessionDataTask *currentSearchTask;

@end
