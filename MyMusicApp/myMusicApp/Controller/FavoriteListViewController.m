//
//  FavoriteListViewController.m
//  myMusicApp
//
//  Created by mac on 2026/3/4.
//

#import "FavoriteListViewController.h"
#import "TrackModel.h"
#import "FavoriteTableViewCell.h"
#import "PlayerViewController.h"
#import "MusiclistManager.h"
#import "PlayerManager.h"
#import "MusicBarView.h"
#import "FavoriteMusicModel.h"
#import "LikeManager.h"
#import <Masonry/Masonry.h>

@interface FavoriteListViewController () <UITableViewDelegate, UITableViewDataSource>

@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) NSMutableArray *musicList;

@end

@implementation FavoriteListViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title = @"我收藏的";
    self.view.backgroundColor = [UIColor blackColor];
    
    self.navigationController.navigationBar.barTintColor = [UIColor blackColor];
    self.navigationController.navigationBar.tintColor = [UIColor whiteColor];
    self.navigationController.navigationBar.titleTextAttributes = @{NSForegroundColorAttributeName: [UIColor whiteColor]};
    
    UIBarButtonItem *backItem = [[UIBarButtonItem alloc] init];
    self.navigationItem.backBarButtonItem = backItem;
    
    // 或者如果你想要自定义左边的返回按钮
    // UIBarButtonItem *leftButton = [[UIBarButtonItem alloc] initWithTitle:@"返回"
    //                                                                style:UIBarButtonItemStylePlain
    //                                                               target:self
    //                                                               action:@selector(backButtonClicked)];
    // self.navigationItem.leftBarButtonItem = leftButton;
    
    self.musicList = [NSMutableArray arrayWithArray:self.favoriteMusicList];
    
    [self setupTableView];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(handleFavoriteChanged:)
                                                     name:@"TrackDidFavoriteNotification"
                                                   object:nil];
}

// 如果使用自定义返回按钮，需要添加这个方法
// - (void)backButtonClicked {
//     [self.navigationController popViewControllerAnimated:YES];
// }

- (void)setupTableView {
    self.tableView = [[UITableView alloc] initWithFrame:self.view.bounds];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    self.tableView.backgroundColor = [UIColor blackColor];
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    [self.tableView registerClass:[FavoriteTableViewCell class] forCellReuseIdentifier:@"FavoriteCell"];
    [self.view addSubview:self.tableView];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.musicList.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    FavoriteTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"FavoriteCell" forIndexPath:indexPath];
    TrackModel *track = self.musicList[indexPath.row];
    [cell configureWithTrack:track];
    
    __weak typeof(self) weakSelf = self;
    cell.unlikeBlock = ^{
        [[FavoriteMusicModel shared] removeFavorite:[track.trackID integerValue]];
        [[LikeManager sharedManager] removeFromLiked:track];
        [weakSelf.musicList removeObjectAtIndex:indexPath.row];
        [weakSelf.tableView deleteRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationFade];
        [[NSNotificationCenter defaultCenter] postNotificationName:@"TrackDidFavoriteNotification" object:nil];
    };
    
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 70;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    
    TrackModel *track = self.musicList[indexPath.row];
    
    MusiclistManager *list = [MusiclistManager sharedManager];
    list.playlist = self.musicList;
    list.currentIndex = indexPath.row;
    
    [[PlayerManager sharedManager] playTrack:track];
    
    MusicBarView *bar = [MusicBarView sharedInstance];
    [bar updateWithTrack:track.trackName artist:track.artist imageURL:track.imageURL];
    bar.hidden = NO;
    
    PlayerViewController *playerVC = [[PlayerViewController alloc] init];
    playerVC.trackModel = track;
    playerVC.fromMusicBar = NO;
    [self.navigationController pushViewController:playerVC animated:YES];
}

- (void)handleFavoriteChanged:(NSNotification *)notification {
    // 重新从数据库加载收藏列表
    NSArray *favorites = [[FavoriteMusicModel shared] getAllFavorites];
    NSMutableArray *newList = [NSMutableArray array];
    
    for (FavoriteMusicModel *item in favorites) {
        TrackModel *track = [[TrackModel alloc] init];
        track.trackID = [item.trackID stringValue];
        track.trackName = item.trackName;
        track.artist = item.artist;
        track.imageURL = item.imageURL;
        track.playURL = item.playURL;
        [newList addObject:track];
    }
    
    self.musicList = newList;
    [self.tableView reloadData];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
