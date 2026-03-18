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
    
    self.resultTableView = [[UITableView alloc] initWithFrame:CGRectMake(0, 0, screenWidth, screenHeight - 120)];
    self.resultTableView.delegate = self;
    self.resultTableView.dataSource = self;
    self.resultTableView.backgroundColor = [UIColor clearColor];
    self.resultTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    [self.resultTableView registerClass:[ResultTableViewCell class] forCellReuseIdentifier:@"ResultTableViewCell"];
    [self.blurView.contentView addSubview:self.resultTableView];
}

- (void)fetchFeaturedPlaylists {
    PlaylistManager *manager = [PlaylistManager sharedManager];
    [manager searchPlaylistsWithKeyword:@"热门" limit:10 completion:^(NSArray<PlaylistModel *> *playlists, NSError *error) {
        if (error || playlists.count == 0) {
            return;
        }
        self.playlists = playlists;
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.recommendCollectionView reloadData];
        });
    }];
}

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.playlists.count;
}

- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    RecommendCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"cell" forIndexPath:indexPath];
    NSNumber *playlistID = (NSNumber *)self.playlists[indexPath.item];
    PlaylistManager *manager = [PlaylistManager sharedManager];
    [manager getPlaylistDetailWithID:playlistID completion:^(PlaylistModel *playlist, NSArray<TrackModel *> *tracks, NSError *error) {
        if (error) {
            return;
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            RecommendCollectionViewCell *targetCell = (RecommendCollectionViewCell *)[collectionView cellForItemAtIndexPath:indexPath];
            [targetCell configureWithModel:playlist];
        });
    }];
    return cell;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    NSNumber *playlistID = self.playlists[indexPath.item];
    PlaylistManager *playlistManager = [PlaylistManager sharedManager];
    [playlistManager getPlaylistDetailWithID:playlistID completion:^(PlaylistModel *playlist, NSArray<TrackModel *> *tracks, NSError *error) {
        if (error || tracks.count == 0) {
            return;
        }
        TrackModel *firstTrack = tracks.firstObject;
        MusiclistManager *list = [MusiclistManager sharedManager];
        [list playWithPlaylist:tracks index:0];
        
        PlayerManager *playerManager = [PlayerManager sharedManager];
        [playerManager playTrack:firstTrack];
        [playerManager play];
        
        dispatch_async(dispatch_get_main_queue(), ^{
            PlayerViewController *playerVC = [[PlayerViewController alloc] init];
            playerVC.trackModel = firstTrack;
            [self.navigationController pushViewController:playerVC animated:YES];
            
            MusicBarView *musicBar = [MusicBarView sharedInstance];
            [musicBar updateWithTrack:firstTrack.trackName artist:firstTrack.artist imageURL:firstTrack.imageURL];
            [musicBar updatePlayBtn:YES];
        });
    }];
}

- (void)searchBarTextDidBeginEditing:(UISearchBar *)searchBar {
    [searchBar setShowsCancelButton:YES animated:YES];
    self.blurView.hidden = NO;
}

- (void)searchBar:(UISearchBar *)searchBar textDidChange:(NSString *)searchText {
    if (searchText.length == 0) {
        self.resultTracks = nil;
        [self.resultTableView reloadData];
        return;
    }
    
    [self.searchManager searchMusicWithKeywords:searchText limit:30 completion:^(NSArray<TrackModel *> *tracks, NSError *error) {
        if (error) {
            self.resultTracks = nil;
        } else {
            self.resultTracks = tracks;
        }
        
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.resultTableView reloadData];
        });
    }];
}

- (void)searchBarCancelButtonClicked:(UISearchBar *)searchBar {
    [searchBar resignFirstResponder];
    [searchBar setShowsCancelButton:NO animated:YES];
    searchBar.text = @"";
    self.blurView.hidden = YES;
    self.resultTracks = nil;
    [self.resultTableView reloadData];
}

- (void)searchBarSearchButtonClicked:(UISearchBar *)searchBar {
    [searchBar resignFirstResponder];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    ResultTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"ResultTableViewCell" forIndexPath:indexPath];
    TrackModel *model = self.resultTracks[indexPath.item];
    [cell configureWithTrackModel:model];
    
    __weak typeof(self) weakSelf = self;
    cell.tapTableBlock = ^{
        NSLog(@"触发回调 --- 播放地址：%@", model.playURL);
        NSInteger selectedIndex = indexPath.item;
        MusiclistManager *musiclistManager = [MusiclistManager sharedManager];
        [musiclistManager playWithPlaylist:weakSelf.resultTracks index:selectedIndex];
        
        dispatch_async(dispatch_get_main_queue(), ^{
            PlayerManager *playerManager = [PlayerManager sharedManager];
            [playerManager playTrack:model];
            [playerManager play];
            
            PlayerViewController *playerVC = [[PlayerViewController alloc] init];
            playerVC.trackModel = model;
            [weakSelf.navigationController pushViewController:playerVC animated:YES];
            
            MusicBarView *musicBarView = [MusicBarView sharedInstance];
            [musicBarView updateWithTrack:model.trackName artist:model.artist imageURL:model.imageURL];
            [musicBarView updatePlayBtn:YES];
            
            weakSelf.blurView.hidden = YES;
            weakSelf.searchBarView.searchBar.text = @"";
            [weakSelf.searchBarView.searchBar setShowsCancelButton:NO animated:YES];
        });
    };
    return cell;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (self.resultTracks) {
        return self.resultTracks.count;
    } else {
        return 0;
    }
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
}

@end
