//
//  MyViewController.m
//  myMusicApp
//
//  Created by mac on 2025/12/10.
//

#import "MyViewController.h"
#import "FavoriteListViewController.h"
#import "LocalMusicListViewController.h"
#import "HistoryViewController.h"
#import "PersonalView.h"
#import "MenuTableViewCell.h"
#import "TrackModel.h"
#import "MyManager.h"
#import "LoginManager.h"
#import "LikeManager.h"
#import "FavoriteMusicModel.h"
#import "DownloadMusicModel.h"
#import "PlayHistoryModel.h"
#import "CacheManager.h"  // 引入CacheManager
#import "PlaylistFavoriteModel.h"
#import "MyPlaylistViewController.h"
#import "LoginViewController.h"
#import <Masonry/Masonry.h>
#import <SDWebImage/SDWebImage.h>

@interface MyViewController () <UITableViewDelegate, UITableViewDataSource>

@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) PersonalView *personalView;
@property (nonatomic, strong) NSArray *menuTitles;

@end

@implementation MyViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title = @"个人中心";
    self.navigationController.navigationBar.titleTextAttributes = @{NSForegroundColorAttributeName: [UIColor whiteColor]};
    self.navigationController.navigationBar.barTintColor = [UIColor blackColor];
    self.navigationController.navigationBar.tintColor = [UIColor whiteColor];
    
    self.view.backgroundColor = [UIColor blackColor];
    
    [self setupData];
    [self setupPersonalView];
    [self setupTableView];
    
    // 加载数据
    [self loadUserInfo];
    [self loadData];
    
    // 注册通知
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(handleLoginSuccess)
                                                 name:@"LoginSuccessNotification"
                                               object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(loadData)
                                                 name:@"TrackDidFavoriteNotification"
                                               object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(loadData)
                                                 name:@"DownloadStatusChanged"
                                               object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(loadData)
                                                 name:@"PlayHistoryUpdated"  // 播放历史更新时刷新
                                               object:nil];

    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(loadData)
                                                 name:@"CacheStatusChanged"
                                               object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(loadUserInfo)
                                                 name:@"UserInfoUpdatedNotification"
                                               object:nil];

    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(handleLogoutSuccess)
                                                 name:@"LogoutSuccessNotification"
                                               object:nil];
}

- (void)setupData {
    self.favoriteMusicList = [NSMutableArray array];
    self.historyMusicList = [NSMutableArray array];
    self.localMusicList = [NSMutableArray array];
    self.myPlaylist = [NSMutableArray array];
    
    self.menuTitles = @[@"我收藏的", @"最近播放", @"本地音乐", @"我的歌单"];
}

- (void)setupPersonalView {
    self.personalView = [[PersonalView alloc] initWithFrame:CGRectMake(0, 0, self.view.frame.size.width - 32, 120)];
    [self.personalView.avatarButton addTarget:self action:@selector(avatarClick) forControlEvents:UIControlEventTouchUpInside];
}

- (void)setupTableView {
    self.tableView = [[UITableView alloc] initWithFrame:self.view.bounds style:UITableViewStyleGrouped];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    self.tableView.backgroundColor = [UIColor clearColor];
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.alwaysBounceHorizontal = NO;
    self.tableView.alwaysBounceVertical = YES;
    self.tableView.showsHorizontalScrollIndicator = NO;
    self.tableView.showsVerticalScrollIndicator = YES;
    
    [self.tableView registerClass:[MenuTableViewCell class] forCellReuseIdentifier:@"MenuCell"];
    
    self.tableView.tableHeaderView = self.personalView;
    [self.personalView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.equalTo(self.tableView).offset(-32);
        make.height.mas_equalTo(120);
        make.centerX.equalTo(self.tableView);
    }];
    
    [self.view addSubview:self.tableView];
}

- (void)loadData {
    [self loadFavoriteMusic];
    [self loadHistoryMusic];
    [self loadLocalMusic];
    [self loadMyPlaylists];
    [self.tableView reloadData];
}

#pragma mark - 加载收藏音乐
- (void)loadFavoriteMusic {
    NSArray *favorites = [[FavoriteMusicModel shared] getAllFavorites];
    
    if (!favorites || ![favorites isKindOfClass:[NSArray class]]) {
        self.favoriteMusicList = [NSMutableArray array];
        return;
    }
    
    NSMutableArray *array = [NSMutableArray array];
    for (FavoriteMusicModel *item in favorites) {
        TrackModel *track = [[TrackModel alloc] init];
        track.trackID = [item.trackID stringValue];
        track.trackName = item.trackName;
        track.artist = item.artist;
        track.imageURL = item.imageURL;
        track.playURL = item.playURL;
        [array addObject:track];
    }
    
    self.favoriteMusicList = array;
}

#pragma mark - 加载播放历史（按时间倒序，最新的在最上面）
- (void)loadHistoryMusic {
    NSArray *historyList = [[PlayHistoryModel shared] getAllHistory];
    
    if (!historyList || ![historyList isKindOfClass:[NSArray class]]) {
        self.historyMusicList = [NSMutableArray array];
        return;
    }
    
    NSMutableArray *array = [NSMutableArray array];
    for (PlayHistoryModel *item in historyList) {
        TrackModel *track = [[TrackModel alloc] init];
        track.trackID = [item.trackID stringValue];
        track.trackName = item.trackName;
        track.artist = item.artist;
        track.imageURL = item.imageURL;
        track.playURL = item.playURL;
        
        // 检查是否已缓存（用于显示绿色标记）
        track.isCached = [[CacheManager sharedManager] isTrackCached:track.trackID];
        
        [array addObject:track];
    }
    
    // 数据库已经按playTime倒序返回，不需要再reverse
    self.historyMusicList = array;
}

#pragma mark - 加载本地音乐（已下载）
- (void)loadLocalMusic {
    NSArray *downloads = [[DownloadMusicModel shared] getAllDownloads];
    
    if (!downloads || ![downloads isKindOfClass:[NSArray class]]) {
        self.localMusicList = [NSMutableArray array];
        return;
    }
    
    NSMutableArray *array = [NSMutableArray array];
    for (DownloadMusicModel *item in downloads) {
        TrackModel *track = [[TrackModel alloc] init];
        track.trackID = [item.trackID stringValue];
        track.trackName = item.trackName;
        track.artist = item.artist;
        track.imageURL = item.imageURL;
        track.playURL = item.localFilePath;  // 使用本地路径
        
        [array addObject:track];
    }
    
    self.localMusicList = array;
}

#pragma mark - 加载我的歌单（收藏的歌单）
- (void)loadMyPlaylists {
    NSArray<PlaylistFavoriteModel *> *favorites = [[PlaylistFavoriteModel shared] getAllFavoritePlaylists];
    
    if (!favorites || ![favorites isKindOfClass:[NSArray class]]) {
        self.myPlaylist = [NSMutableArray array];
        return;
    }
    
    NSMutableArray *array = [NSMutableArray array];
    for (PlaylistFavoriteModel *item in favorites) {
        PlaylistModel *model = [[PlaylistModel alloc] init];
        model.playlistID = item.playlistID;
        model.playlistName = item.playlistName;
        model.imageURL = item.imageURL;
        model.playlistDescription = item.playlistDescription;
        [array addObject:model];
    }
    
    self.myPlaylist = array;
}

#pragma mark - 加载用户信息
- (void)loadUserInfo {
    // 处理游客登录
    if ([LoginManager sharedManager].isGuestLogin) {
        self.personalView.nameLabel.text = @"游客";
        self.personalView.loginTipLabel.hidden = YES;
        [self.personalView.avatarButton setImage:[UIImage imageNamed:@"default_avatar"]
                                         forState:UIControlStateNormal];
        return;
    }
    
    // 处理已登录用户
    if ([LoginManager sharedManager].isLogin) {
        MyManager *manager = [MyManager sharedManager];
        [manager getAccountInfoWithCompletion:^(NSDictionary *account, NSError *error) {
            if (!error && account) {
                NSDictionary *profile = account[@"profile"];
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (profile[@"nickname"]) {
                        self.personalView.nameLabel.text = profile[@"nickname"];
                    }
                    self.personalView.loginTipLabel.hidden = YES;
                    
                    NSString *avatarURL = profile[@"avatarUrl"];
                    if (avatarURL.length > 0) {
                        [self.personalView.avatarButton sd_setImageWithURL:[NSURL URLWithString:avatarURL]
                                                                   forState:UIControlStateNormal
                                                           placeholderImage:[UIImage imageNamed:@"default_avatar"]];
                    }
                });
            } else {
                dispatch_async(dispatch_get_main_queue(), ^{
                    self.personalView.nameLabel.text = @"未登录";
                    self.personalView.loginTipLabel.hidden = NO;
                    [self.personalView.avatarButton setImage:[UIImage imageNamed:@"default_avatar"]
                                                     forState:UIControlStateNormal];
                });
            }
        }];
    } else {
        self.personalView.nameLabel.text = @"未登录";
        self.personalView.loginTipLabel.hidden = NO;
        [self.personalView.avatarButton setImage:[UIImage imageNamed:@"default_avatar"]
                                         forState:UIControlStateNormal];
    }
}

- (void)avatarClick {
    LoginManager *loginManager = [LoginManager sharedManager];
    if (loginManager.isGuestLogin) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"游客模式" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
        [alert addAction:[UIAlertAction actionWithTitle:@"去登录" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            [self openLoginPage];
        }]];
        [alert addAction:[UIAlertAction actionWithTitle:@"退出游客" style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
            [[LoginManager sharedManager] logout];
        }]];
        [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
        alert.popoverPresentationController.sourceView = self.personalView.avatarButton;
        alert.popoverPresentationController.sourceRect = self.personalView.avatarButton.bounds;
        [self presentViewController:alert animated:YES completion:nil];
        return;
    }

    if (loginManager.isLogin) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"退出登录" message:@"确定要退出当前账号吗？" preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
        [alert addAction:[UIAlertAction actionWithTitle:@"退出" style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
            [[LoginManager sharedManager] logout];
        }]];
        [self presentViewController:alert animated:YES completion:nil];
        return;
    }

    [self openLoginPage];
}

- (void)openLoginPage {
    LoginViewController *loginVC = [[LoginViewController alloc] init];
    if (self.navigationController) {
        [self.navigationController pushViewController:loginVC animated:YES];
    } else {
        UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:loginVC];
        [self presentViewController:nav animated:YES completion:nil];
    }
}

- (void)handleLogoutSuccess {
    [self loadUserInfo];
    [self loadData];
}

- (void)handleLoginSuccess {
    [self loadUserInfo];
    [self loadData];
}

#pragma mark - UITableViewDataSource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.menuTitles.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    MenuTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"MenuCell" forIndexPath:indexPath];
    
    NSString *title = self.menuTitles[indexPath.section];
    
    NSInteger count = 0;
    switch (indexPath.section) {
        case 0:
            count = self.favoriteMusicList.count;
            break;
        case 1:
            count = self.historyMusicList.count;
            break;
        case 2:
            count = self.localMusicList.count;
            break;
        case 3:
            count = self.myPlaylist.count;
            break;
        default:
            break;
    }
    
    [cell configureWithTitle:title count:count];
    return cell;
}

#pragma mark - UITableViewDelegate

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 80;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return section == 0 ? 30 : 4;
}

- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return CGFLOAT_MIN;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *headerView = [[UIView alloc] init];
    headerView.backgroundColor = [UIColor clearColor];
    return headerView;
}

- (UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section {
    return nil;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    
    switch (indexPath.section) {
        case 0: // 我收藏的
        {
            FavoriteListViewController *vc = [[FavoriteListViewController alloc] init];
            vc.favoriteMusicList = self.favoriteMusicList;
            [self.navigationController pushViewController:vc animated:YES];
            break;
        }
        case 1: // 最近播放
        {
            HistoryViewController *vc = [[HistoryViewController alloc] init];
            vc.historyMusicList = self.historyMusicList;
            [self.navigationController pushViewController:vc animated:YES];
            break;
        }
        case 2: // 本地音乐
        {
            LocalMusicListViewController *vc = [[LocalMusicListViewController alloc] init];
            vc.localMusicList = self.localMusicList;
            [self.navigationController pushViewController:vc animated:YES];
            break;
        }
        case 3: // 我的歌单
        {
            MyPlaylistViewController *vc = [[MyPlaylistViewController alloc] init];
            vc.playlists = self.myPlaylist;
            [self.navigationController pushViewController:vc animated:YES];
            break;
        }
        default:
            break;
    }
}

#pragma mark - 内存管理

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
