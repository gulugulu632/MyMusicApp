//
//  MyPlaylistViewController.m
//  myMusicApp
//
//  Created by mac on 2026/3/16.
//

#import "MyPlaylistViewController.h"
#import "PlaylistTableViewCell.h"
#import "PlaylistDetailViewController.h"
#import "PlaylistFavoriteModel.h"
#import <Masonry/Masonry.h>

@interface MyPlaylistViewController () <UITableViewDelegate, UITableViewDataSource>

@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) NSMutableArray<PlaylistModel *> *dataSource;

@end

@implementation MyPlaylistViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title = @"我的歌单";
    self.view.backgroundColor = [UIColor blackColor];
    
    self.navigationController.navigationBar.barTintColor = [UIColor blackColor];
    self.navigationController.navigationBar.tintColor = [UIColor whiteColor];
    self.navigationController.navigationBar.titleTextAttributes = @{NSForegroundColorAttributeName: [UIColor whiteColor]};
    
    self.dataSource = [NSMutableArray arrayWithArray:self.playlists ?: @[]];

    [self setupCustomBackButton];
    [self setupTableView];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(handlePlaylistFavoriteChanged)
                                                 name:@"PlaylistFavoriteChanged"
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
    self.tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, top, self.view.bounds.size.width, self.view.bounds.size.height - top) style:UITableViewStylePlain];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    self.tableView.backgroundColor = [UIColor blackColor];
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    [self.tableView registerClass:[PlaylistTableViewCell class] forCellReuseIdentifier:@"PlaylistCell"];
    [self.view addSubview:self.tableView];
}

- (void)handlePlaylistFavoriteChanged {
    // 重新从数据库加载歌单收藏
    NSArray<PlaylistFavoriteModel *> *favorites = [[PlaylistFavoriteModel shared] getAllFavoritePlaylists];
    NSMutableArray *list = [NSMutableArray array];
    for (PlaylistFavoriteModel *fav in favorites) {
        PlaylistModel *model = [[PlaylistModel alloc] init];
        model.playlistID = fav.playlistID;
        model.playlistName = fav.playlistName;
        model.imageURL = fav.imageURL;
        model.playlistDescription = fav.playlistDescription;
        [list addObject:model];
    }
    self.dataSource = list;
    [self.tableView reloadData];
}

#pragma mark - UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataSource.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    PlaylistTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"PlaylistCell" forIndexPath:indexPath];
    PlaylistModel *model = self.dataSource[indexPath.row];
    [cell configureWithPlaylists:model];
    return cell;
}

#pragma mark - UITableViewDelegate

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 80;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    
    PlaylistModel *model = self.dataSource[indexPath.row];
    
    PlaylistDetailViewController *detailVC = [[PlaylistDetailViewController alloc] init];
    [detailVC loadDataWithType:DetailTypePlaylist ID:model.playlistID];
    [self.navigationController pushViewController:detailVC animated:YES];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end

