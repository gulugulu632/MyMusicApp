//
//  SearchViewController.m
//  myMusicApp
//
//  Created by mac on 2025/12/10.
//

#import "SearchViewController.h"
#import "RecommendCollectionViewCell.h"
#import "PlayerViewController.h"
#import "MusicBarView.h"
#import "SearchBarView.h"
#import "ResultTableViewCell.h"
#import "MusiclistManager.h"
#import "PlayerManager.h"

@interface SearchViewController ()<UITableViewDelegate, UITableViewDataSource, UICollectionViewDelegate, UICollectionViewDataSource, UISearchBarDelegate>

@property (nonatomic, strong) SearchBarView *searchBarView;
@property (nonatomic, strong) UICollectionView *recommendCollectionView;
@property (nonatomic, strong) UIVisualEffectView *blurView;
@property (nonatomic, strong) UITableView *resultTableView;
@property (nonatomic, copy) NSString *currentSearchKeyword;

- (void)performSearchWithKeyword:(NSString *)keyword;
- (void)clearSearchResults;
- (void)showMessage:(NSString *)message;
- (void)playPlaylistTracks:(NSArray<TrackModel *> *)tracks;

@end

@implementation SearchViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor blackColor];
    
    [self setupSearchBarView];
    [self setupCollectionView];
    [self setupSearchManager];
    [self setupResultView];
    [self fetchFeaturedPlaylists];
}

- (void)setupSearchBarView {
    CGFloat screenWidth = [UIScreen mainScreen].bounds.size.width;
    
    self.searchBarView = [[SearchBarView alloc] initWithFrame:CGRectMake(0, 30, screenWidth, 100)];
    self.searchBarView.searchBar.delegate = self;
    UITextField *searchField = [self.searchBarView.searchBar valueForKey:@"searchField"];
    searchField.textColor = [UIColor whiteColor];
    [self.view addSubview:self.searchBarView];
}

- (void)setupCollectionView {
    CGFloat screenWidth = [UIScreen mainScreen].bounds.size.width;
    CGFloat screenHeight = [UIScreen mainScreen].bounds.size.height;
    
    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
    layout.minimumLineSpacing = 10;
    layout.minimumInteritemSpacing = 10;
    CGFloat itemWidth = (screenWidth - 30) / 2;
    layout.itemSize = CGSizeMake(itemWidth, 180);

    self.recommendCollectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 120, screenWidth, screenHeight - 120) collectionViewLayout:layout];
    self.recommendCollectionView.backgroundColor = [UIColor blackColor];
    self.recommendCollectionView.delegate = self;
    self.recommendCollectionView.dataSource = self;
    [self.recommendCollectionView registerClass:[RecommendCollectionViewCell class] forCellWithReuseIdentifier:@"cell"];
    
    [self.view addSubview:self.recommendCollectionView];
}

- (void)setupSearchManager {
    self.searchManager = [SearchManager sharedManager];
}

- (void)setupResultView {
    CGFloat screenWidth = [UIScreen mainScreen].bounds.size.width;
    CGFloat screenHeight = [UIScreen mainScreen].bounds.size.height;
    
    UIBlurEffect *blurEffect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleDark];
    self.blurView = [[UIVisualEffectView alloc] initWithEffect:blurEffect];
    self.blurView.alpha = 0.95;
    self.blurView.hidden = YES;
    self.blurView.frame = CGRectMake(0, 120, screenWidth, screenHeight - 120);
    [self.view addSubview:self.blurView];
    
    self.resultTableView = [[UITableView alloc] initWithFrame:CGRectMake(0, 120, screenWidth, screenHeight - 120)];
    self.resultTableView.delegate = self;
    self.resultTableView.dataSource = self;
    self.resultTableView.backgroundColor = [UIColor clearColor];
    self.resultTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.resultTableView.rowHeight = 60;
    self.resultTableView.estimatedRowHeight = 0;
    self.resultTableView.hidden = YES;
    [self.resultTableView registerClass:[ResultTableViewCell class] forCellReuseIdentifier:@"ResultTableViewCell"];
    [self.view addSubview:self.resultTableView];
}

- (void)fetchFeaturedPlaylists {
    PlaylistManager *manager = [PlaylistManager sharedManager];
    [manager searchPlaylistsWithKeyword:@"热门" limit:10 completion:^(NSArray<NSNumber *> *playlistIDs, NSError *error) {
        if (error || playlistIDs.count == 0) {
            return;
        }
        
        NSMutableArray<PlaylistModel *> *playlistModels = [NSMutableArray array];
        dispatch_group_t group = dispatch_group_create();
        
        for (NSNumber *playlistID in playlistIDs) {
            NSString *playlistIDString = [playlistID isKindOfClass:[NSNumber class]] ? playlistID.stringValue : (NSString *)playlistID;
            if (playlistIDString.length == 0) {
                continue;
            }
            
            dispatch_group_enter(group);
            [manager getPlaylistDetailWithID:playlistIDString completion:^(PlaylistModel *playlist, NSArray<TrackModel *> *tracks, NSError *error) {
                if (!error && playlist) {
                    @synchronized (playlistModels) {
                        [playlistModels addObject:playlist];
                    }
                }
                dispatch_group_leave(group);
            }];
        }
        
        dispatch_group_notify(group, dispatch_get_main_queue(), ^{
            self.playlists = playlistModels.copy;
            [self.recommendCollectionView reloadData];
        });
    }];
}

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.playlists.count;
}

- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    RecommendCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"cell" forIndexPath:indexPath];
    PlaylistModel *playlist = self.playlists[indexPath.item];
    [cell configureWithModel:playlist];
    return cell;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    PlaylistModel *playlist = self.playlists[indexPath.item];
    if (playlist.playlistID.length == 0) {
        return;
    }
    
    [[PlaylistManager sharedManager] getPlaylistDetailWithID:playlist.playlistID completion:^(PlaylistModel *playlistModel, NSArray<TrackModel *> *tracks, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (error || tracks.count == 0) {
                [self showMessage:@"该歌单暂时无法播放"];
                return;
            }

            [self playPlaylistTracks:tracks];
        });
    }];
}

- (void)searchBarTextDidBeginEditing:(UISearchBar *)searchBar {
    [searchBar setShowsCancelButton:YES animated:YES];
    self.blurView.hidden = NO;
    [self.view bringSubviewToFront:self.blurView];
    [self.view bringSubviewToFront:self.resultTableView];
    [self.view bringSubviewToFront:self.searchBarView];
}

- (void)searchBar:(UISearchBar *)searchBar textDidChange:(NSString *)searchText {
    [self.searchDebounceTimer invalidate];
    self.searchDebounceTimer = nil;

    NSString *keyword = [searchText stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    self.currentSearchKeyword = keyword;

    if (keyword.length == 0) {
        [self.searchManager cancelCurrentSearch];
        [self clearSearchResults];
        return;
    }

    self.blurView.hidden = NO;
    [self.view bringSubviewToFront:self.blurView];
    [self.view bringSubviewToFront:self.resultTableView];
    [self.view bringSubviewToFront:self.searchBarView];
    NSLog(@"实时搜索关键词: %@", keyword);
    [self performSearchWithKeyword:keyword];
}

- (void)searchBarCancelButtonClicked:(UISearchBar *)searchBar {
    [searchBar resignFirstResponder];
    [searchBar setShowsCancelButton:NO animated:YES];
    searchBar.text = @"";
    self.blurView.hidden = YES;
    self.resultTableView.hidden = YES;
    self.currentSearchKeyword = @"";
    [self.searchDebounceTimer invalidate];
    self.searchDebounceTimer = nil;
    [self.searchManager cancelCurrentSearch];
    [self clearSearchResults];
}

- (void)searchBarSearchButtonClicked:(UISearchBar *)searchBar {
    [searchBar resignFirstResponder];
}

- (void)searchDebounceTimerFired:(NSTimer *)timer {
    NSString *keyword = timer.userInfo;
    [self performSearchWithKeyword:keyword];
}

- (void)performSearchWithKeyword:(NSString *)keyword {
    if (keyword.length == 0) return;

    [self.searchManager searchMusicWithKeywords:keyword limit:30 completion:^(NSArray<TrackModel *> *tracks, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (![self.currentSearchKeyword isEqualToString:keyword]) {
                return;
            }

            self.resultTracks = tracks ?: @[];
            NSLog(@"实时搜索结果数: %lu", (unsigned long)self.resultTracks.count);
            self.blurView.hidden = NO;
            self.resultTableView.hidden = NO;
            [self.view bringSubviewToFront:self.blurView];
            [self.view bringSubviewToFront:self.resultTableView];
            [self.view bringSubviewToFront:self.searchBarView];
            [self.resultTableView reloadData];
        });
    }];
}

- (void)clearSearchResults {
    self.resultTracks = @[];
    self.resultTableView.hidden = YES;
    [self.resultTableView reloadData];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    ResultTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"ResultTableViewCell" forIndexPath:indexPath];
    TrackModel *model = self.resultTracks[indexPath.item];
    [cell configureWithTrackModel:model];
    
    __weak typeof(self) weakSelf = self;
    __weak typeof(cell) weakCell = cell;
    cell.tapTableBlock = ^{
        NSIndexPath *currentIndexPath = [weakSelf.resultTableView indexPathForCell:weakCell];
        if (!currentIndexPath || currentIndexPath.row >= weakSelf.resultTracks.count) return;

        [weakSelf playSearchResultAtIndex:currentIndexPath.row];
    };
    return cell;
}

- (void)playSearchResultAtIndex:(NSInteger)index {
    if (index < 0 || index >= self.resultTracks.count) return;

    TrackModel *model = self.resultTracks[index];
    if (model.playURL.length == 0 && model.trackID.length > 0) {
        [[PlaylistManager sharedManager] getTrackPlayURLWithID:model.trackID completion:^(NSString *playURL, NSError *error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (error || playURL.length == 0) {
                    [self showMessage:@"该歌曲暂时无法播放"];
                    return;
                }

                model.playURL = playURL;
                [self playSearchResultAtIndex:index];
            });
        }];
        return;
    }

    NSLog(@"触发回调 --- 播放地址：%@", model.playURL);

    MusiclistManager *musiclistManager = [MusiclistManager sharedManager];
    [musiclistManager playWithPlaylist:self.resultTracks index:index];

    PlayerManager *playerManager = [PlayerManager sharedManager];
    [playerManager playTrack:model];

    PlayerViewController *playerVC = [[PlayerViewController alloc] init];
    playerVC.trackModel = model;
    playerVC.fromMusicBar = NO;
    [self.navigationController pushViewController:playerVC animated:YES];

    MusicBarView *musicBarView = [MusicBarView sharedInstance];
    [musicBarView updateWithTrack:model.trackName artist:model.artist imageURL:model.imageURL];
    [musicBarView updatePlayBtn:playerManager.isPlaying];
    musicBarView.hidden = NO;

    self.blurView.hidden = YES;
    self.resultTableView.hidden = YES;
    self.searchBarView.searchBar.text = @"";
    [self.searchBarView.searchBar setShowsCancelButton:NO animated:YES];
    self.currentSearchKeyword = @"";
    [self.searchDebounceTimer invalidate];
    self.searchDebounceTimer = nil;
    [self.searchManager cancelCurrentSearch];
    [self clearSearchResults];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.resultTracks.count;
}

- (void)playPlaylistTracks:(NSArray<TrackModel *> *)tracks {
    NSInteger firstPlayableIndex = NSNotFound;
    TrackModel *firstPlayableTrack = nil;

    for (NSInteger i = 0; i < tracks.count; i++) {
        TrackModel *track = tracks[i];
        if (track.playURL.length > 0) {
            firstPlayableIndex = i;
            firstPlayableTrack = track;
            break;
        }
    }

    if (!firstPlayableTrack) {
        [self showMessage:@"该歌单暂时无法播放"];
        return;
    }

    [[MusiclistManager sharedManager] playWithPlaylist:tracks index:firstPlayableIndex];

    PlayerManager *playerManager = [PlayerManager sharedManager];
    [playerManager playTrack:firstPlayableTrack];

    MusicBarView *musicBarView = [MusicBarView sharedInstance];
    [musicBarView updateWithTrack:firstPlayableTrack.trackName
                           artist:firstPlayableTrack.artist
                         imageURL:firstPlayableTrack.imageURL];
    [musicBarView updatePlayBtn:playerManager.isPlaying];
    musicBarView.hidden = NO;

    PlayerViewController *playerVC = [[PlayerViewController alloc] init];
    playerVC.trackModel = firstPlayableTrack;
    playerVC.fromMusicBar = NO;
    [self.navigationController pushViewController:playerVC animated:YES];
}

- (void)showMessage:(NSString *)message {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:nil
                                                                   message:message
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [self presentViewController:alert animated:YES completion:^{
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [alert dismissViewControllerAnimated:YES completion:nil];
        });
    }];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
    [self.searchDebounceTimer invalidate];
    self.searchDebounceTimer = nil;
}

- (void)dealloc {
    [self.searchDebounceTimer invalidate];
    [self.searchManager cancelCurrentSearch];
}

@end
