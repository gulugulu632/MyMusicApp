//
//  HomeViewController.m
//  myMusicApp
//
//  Created by mac on 2025/12/10.
//

#import "HomeViewController.h"
#import "PlaylistDetailViewController.h"
#import "HeaderView.h"
#import "MusicBarView.h"
#import "PlayerViewController.h"
#import "AlbumTableViewCell.h"
#import "PlaylistTableViewCell.h"
#import "ArtistTableViewCell.h"

@interface HomeViewController ()<UITableViewDelegate, UITableViewDataSource>

@property (nonatomic, strong) HeaderView *headerView;
@property (nonatomic, strong) UITableView *tableView;

@end

@implementation HomeViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    CGFloat screenWidth = [UIScreen mainScreen].bounds.size.width;
    
    self.view.backgroundColor = [UIColor blackColor];
    
    self.navigationController.navigationBarHidden = YES;
    
    self.headerView = [[HeaderView alloc] initWithFrame:CGRectMake(0, 70, screenWidth, 40)];
    [self.view addSubview:self.headerView];
    
    self.tableView = [[UITableView alloc] init];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    self.tableView.backgroundColor = [UIColor blackColor];
    [self.view addSubview:self.tableView];
    
    [self.tableView registerClass:[PlaylistTableViewCell class] forCellReuseIdentifier:@"playlistCell"];
    [self fetchFeaturedPlaylists];
    [self.tableView registerClass:[AlbumTableViewCell class] forCellReuseIdentifier:@"albumCell"];
    [self fetchFeaturedAlbums];
    [self.tableView registerClass:[ArtistTableViewCell class] forCellReuseIdentifier:@"artistCell"];
    [self fetchFeaturedArtists];
    
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self resetTableViewFrame];
}

- (void)resetTableViewFrame {
    CGFloat screenWidth = [UIScreen mainScreen].bounds.size.width;
    CGFloat screenHeight = [UIScreen mainScreen].bounds.size.height;
    MusicBarView *musicBarView = [MusicBarView sharedInstance];
    CGFloat tableViewHeight;
    if (musicBarView.hidden == YES) {
        tableViewHeight = screenHeight - 203;
    } else {
        tableViewHeight = screenHeight - 253;
    }
    self.tableView.frame = CGRectMake(0, 120, screenWidth, tableViewHeight);
}

- (void)fetchFeaturedPlaylists {
    self.playlistManager = [PlaylistManager sharedManager];
    NSArray *keywords = @[@"pop", @"rock", @"kpop", @"hiphop", @"jazz", @"classical", @"edm"];
    NSString *randomKeyword = keywords[arc4random_uniform((uint32_t)keywords.count)];
    [self.playlistManager searchPlaylistsWithKeyword:randomKeyword limit:10 completion:^(NSArray<PlaylistModel *> *playlistIDs, NSError *error) {
        if (error) {
            return;
        }
        NSMutableArray *playlistModels = [NSMutableArray array];
        dispatch_group_t group = dispatch_group_create();
        
        for (NSNumber *playlistID in playlistIDs) {
            dispatch_group_enter(group);
            
            NSString *idString = nil;
            if (playlistID && ![playlistID isEqual:[NSNull null]]) {
                idString = [playlistID stringValue];
            }
            
            if (idString && idString.length > 0) {
                [self.playlistManager getPlaylistDetailWithID:idString completion:^(PlaylistModel *playlist, NSArray<TrackModel *> *tracks, NSError *error) {
                    if (!error && playlist) {
                        @synchronized (playlistModels) {
                            [playlistModels addObject:playlist];
                        }
                    }
                    dispatch_group_leave(group);
                }];
            } else {
                NSLog(@"警告：遇到无效的歌单ID");
                dispatch_group_leave(group);
            }
        }
        dispatch_group_notify(group, dispatch_get_main_queue(), ^{
            self.playlists = playlistModels.copy;
            
            NSMutableArray <NSArray<PlaylistModel*>*> *groups = [NSMutableArray array];
            for (int i = 0; i < 2; i++) {
                NSInteger startIndex = i * 5;
                if (startIndex >= playlistModels.count) {
                    break;
                }
                NSInteger remainCount = playlistModels.count - startIndex;
                NSInteger takeCount = 5;
                if (remainCount < 5) {
                    takeCount = remainCount;
                }
                NSArray<PlaylistModel*> *group = [playlistModels subarrayWithRange:NSMakeRange(startIndex, takeCount)];
                [groups addObject:group];
            }
            self.playlistGroups = groups;
            
            [self.tableView reloadData];
        });
    }];
}

- (void)fetchFeaturedAlbums {
    self.albumManager = [AlbumManager sharedManager];
    [self.albumManager getRandomAlbums:^(NSArray<AlbumModel *> *albums, NSError *error) {
        if (error) {
            return;
        }
        self.albums = albums;
        NSMutableArray <NSArray<AlbumModel*>*> *albumGroups = [NSMutableArray array];
        for (int i = 0; i < 2; i++) {
            NSInteger startIndex = i * 5;
            if (startIndex >= self.albums.count) {
                break;
            }
            NSInteger remainCount = self.albums.count - startIndex;
            NSInteger takeCount = 5;
            if (remainCount < 5) {
                takeCount = remainCount;
            }
            NSArray<AlbumModel*> *group = [self.albums subarrayWithRange:NSMakeRange(startIndex, takeCount)];
            [albumGroups addObject:group];
        }
        self.albumGroups = albumGroups;
        
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.tableView reloadData];
        });
    }];
}

- (void)fetchFeaturedArtists {
    self.artistManager = [ArtistManager sharedManager];
    [self.artistManager getArtistsWithLimit:15 completion:^(NSArray<ArtistModel *> *artists, NSError *error) {
        if (error) {
            return;
        }
        
        self.artists = artists;
        NSMutableArray <NSArray<ArtistModel*>*> *artistGroups = [NSMutableArray array];
        for (int i = 0; i < 3; i++) {
            NSInteger startIndex = i * 5;
            if (startIndex >= self.artists.count) {
                break;
            }
            NSInteger remainCount = self.artists.count - startIndex;
            NSInteger takeCount = 5;
            if (remainCount < 5) {
                takeCount = remainCount;
            }
            NSArray<ArtistModel*> *group = [self.artists subarrayWithRange:NSMakeRange(startIndex, takeCount)];
            [artistGroups addObject:group];
        }
        self.artistGroups = artistGroups;
        
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.tableView reloadData];
        });
    }];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section <= 1) {
        PlaylistTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"playlistCell" forIndexPath:indexPath];
        cell.backgroundColor = [UIColor blackColor];
        
        __weak typeof(self) weakSelf = self;
        cell.tapTableViewBlock = ^(PlaylistModel *playlist) {
            PlaylistDetailViewController *detailVC = [[PlaylistDetailViewController alloc] init];
            [detailVC loadDataWithType:DetailTypePlaylist ID:playlist.playlistID];
            [weakSelf.navigationController pushViewController:detailVC animated:YES];
        };
        if (indexPath.section == 0) {
            if (self.playlistGroups.count > 0) {
                NSArray<PlaylistModel*> *currentGroup = self.playlistGroups[0];
                [cell configureWithPlaylists:currentGroup];
            } else {
                [cell configureWithPlaylists:@[]];
            }
            cell.sectionLabel.text = @"推荐歌单";
        } else if (indexPath.section == 1) {
            if (self.playlistGroups.count > 1) {
                NSArray<PlaylistModel*> *currentGroup = self.playlistGroups[1];
                [cell configureWithPlaylists:currentGroup];
            } else {
                [cell configureWithPlaylists:@[]];
            }
            cell.sectionLabel.text = @"雷达歌单";
        }
        return cell;
    } else if (indexPath.section >= 2 && indexPath.section < 4) {
        AlbumTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"albumCell" forIndexPath:indexPath];
        cell.backgroundColor = [UIColor blackColor];
        
        __weak typeof(self) weakSelf = self;
        cell.tapTableViewBlock = ^(AlbumModel *album) {
            PlaylistDetailViewController *detailVC = [[PlaylistDetailViewController alloc] init];
            [detailVC loadDataWithType:DetailTypeAlbum ID:album.albumID];
            [weakSelf.navigationController pushViewController:detailVC animated:YES];
        };
        if (indexPath.section == 2) {
            cell.sectionLabel.text = @"推荐专辑";
            if (self.albumGroups.count > 0 && self.albumGroups[0].count > 0) {
                [cell configureWithAlbums:self.albumGroups[0]];
            } else {
                [cell configureWithAlbums:@[]];
            }
        } else {
            cell.sectionLabel.text = @"精选专辑";
            if (self.albumGroups.count > 1 && self.albumGroups[1].count > 0) {
                [cell configureWithAlbums:self.albumGroups[1]];
            } else {
                [cell configureWithAlbums:@[]];
            }
        }
        return cell;
    } else {
        ArtistTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"artistCell" forIndexPath:indexPath];
        cell.backgroundColor = [UIColor blackColor];
        
        __weak typeof(self) weakSelf = self;
        cell.tapTableViewBlock = ^(ArtistModel *artist) {
            PlaylistDetailViewController *detailVC = [[PlaylistDetailViewController alloc] init];
            [detailVC loadDataWithType:DetailTypeArtist ID:artist.artistID];
            [weakSelf.navigationController pushViewController:detailVC animated:YES];
        };
        
        if (indexPath.section == 4) {
            if (self.artistGroups.count > 0) {
                NSArray<ArtistModel*> *currentGroup = self.artistGroups[0];
                [cell configureWithArtists:currentGroup];
            } else {
                [cell configureWithArtists:@[]];
            }
            cell.sectionLabel.text = @"热门歌手";
        } else if (indexPath.section == 5) {
            if (self.artistGroups.count > 1) {
                NSArray<ArtistModel*> *currentGroup = self.artistGroups[1];
                [cell configureWithArtists:currentGroup];
            } else {
                [cell configureWithArtists:@[]];
            }
            cell.sectionLabel.text = @"当红艺人";
        } else if (indexPath.section == 6) {
            if (self.artistGroups.count > 2) {
                NSArray<ArtistModel*> *currentGroup = self.artistGroups[2];
                [cell configureWithArtists:currentGroup];
            } else {
                [cell configureWithArtists:@[]];
            }
            cell.sectionLabel.text = @"精选歌手";
        }
        return cell;
    }
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 7;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section <= 1) {
        return 200;
    } else {
        return 280;
    }
}

@end
