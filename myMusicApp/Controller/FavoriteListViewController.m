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

    [self setupCustomBackButton];
    [self setupTableView];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(handleFavoriteChanged:)
                                                     name:@"TrackDidFavoriteNotification"
                                                   object:nil];
}

- (void)setupCustomBackButton {
    UIButton *backButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [backButton setImage:[UIImage imageNamed:@"Return.png"] forState:UIControlStateNormal];
    [backButton addTarget:self action:@selector(backButtonTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:backButton];

    [backButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.view).offset(10);
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop).offset(5);
        make.width.height.mas_equalTo(40);
    }];
}

- (void)backButtonTapped {
    if (self.navigationController.viewControllers.count > 1) {
        [self.navigationController popViewControllerAnimated:YES];
    } else if (self.presentingViewController || self.navigationController.presentingViewController) {
        [self dismissViewControllerAnimated:YES completion:nil];
    }
}

- (void)setupTableView {
    CGFloat top = self.view.safeAreaInsets.top + 50;
    self.tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, top, self.view.bounds.size.width, self.view.bounds.size.height - top)];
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
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;

        NSString *trackID = track.trackID;
        NSUInteger currentIndex = [strongSelf indexOfTrackID:trackID inList:strongSelf.musicList];
        if (currentIndex == NSNotFound) {
            [strongSelf.tableView reloadData];
            return;
        }

        [[FavoriteMusicModel shared] removeFavorite:trackID.integerValue];
        [[LikeManager sharedManager] removeFromLiked:track];
        NSIndexPath *currentIndexPath = [NSIndexPath indexPathForRow:currentIndex inSection:0];
        [strongSelf.musicList removeObjectAtIndex:currentIndex];
        [strongSelf.tableView deleteRowsAtIndexPaths:@[currentIndexPath] withRowAnimation:UITableViewRowAnimationFade];
        [[NSNotificationCenter defaultCenter] postNotificationName:@"TrackDidFavoriteNotification" object:nil];
    };
    
    return cell;
}

- (NSUInteger)indexOfTrackID:(NSString *)trackID inList:(NSArray<TrackModel *> *)list {
    if (trackID.length == 0) {
        return NSNotFound;
    }
    for (NSUInteger index = 0; index < list.count; index++) {
        TrackModel *item = list[index];
        if ([item.trackID isEqualToString:trackID]) {
            return index;
        }
    }
    return NSNotFound;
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
