//
//  HistoryViewController.m
//  myMusicApp
//
//  Created by mac on 2026/3/5.
//

#import "HistoryViewController.h"
#import "TrackModel.h"
#import "HistoryTableViewCell.h"
#import "PlayerViewController.h"
#import "MusiclistManager.h"
#import "PlayerManager.h"
#import "MusicBarView.h"
#import "PlayHistoryModel.h"
#import "CacheManager.h"
#import <Masonry/Masonry.h>

@interface HistoryViewController () <UITableViewDelegate, UITableViewDataSource>

@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) NSMutableArray *musicList;

@end

@implementation HistoryViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title = @"最近播放";
    self.view.backgroundColor = [UIColor blackColor];
    
    self.navigationController.navigationBar.barTintColor = [UIColor blackColor];
    self.navigationController.navigationBar.tintColor = [UIColor whiteColor];
    self.navigationController.navigationBar.titleTextAttributes = @{NSForegroundColorAttributeName: [UIColor whiteColor]};
    
    self.musicList = [NSMutableArray array];

    [self setupCustomBackButton];
    [self setupTableView];
    
    [self loadHistoryData];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(handleHistoryChanged)
                                                 name:@"PlayHistoryUpdated"
                                               object:nil];

    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(handleHistoryChanged)
                                                 name:@"CacheStatusChanged"
                                               object:nil];
}

#pragma mark - 加载历史数据
- (void)loadHistoryData {
    // 修正：使用 getAllHistory 而不是 queryAllModels
    NSArray *historyList = [[PlayHistoryModel shared] getAllHistory];
    
    // 处理空值情况
    if (!historyList || ![historyList isKindOfClass:[NSArray class]]) {
        self.musicList = [NSMutableArray array];
        [self.tableView reloadData];
        return;
    }
    
    NSMutableArray *newList = [NSMutableArray array];
    
    for (PlayHistoryModel *item in historyList) {
        TrackModel *track = [[TrackModel alloc] init];
        track.trackID = [item.trackID stringValue];
        track.trackName = item.trackName;
        track.artist = item.artist;
        track.imageURL = item.imageURL;
        track.playURL = item.playURL;  // 添加playURL，便于再次播放
        track.isCached = [[CacheManager sharedManager] isTrackCached:track.trackID];
        [newList addObject:track];
    }
    
    // getAllHistory 已按播放时间倒序返回
    self.musicList = newList;
    [self.tableView reloadData];
}

- (void)handleHistoryChanged {
    [self loadHistoryData]; // 直接调用 loadHistoryData
}

#pragma mark - 设置UI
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
    [self.tableView registerClass:[HistoryTableViewCell class] forCellReuseIdentifier:@"HistoryCell"];
    [self.view addSubview:self.tableView];
}

#pragma mark - UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.musicList.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    HistoryTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"HistoryCell" forIndexPath:indexPath];
    TrackModel *track = self.musicList[indexPath.row];
    [cell configureWithTrack:track];
    
    __weak typeof(self) weakSelf = self;
    cell.deleteBlock = ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;

        NSString *trackID = track.trackID;
        NSUInteger currentIndex = [strongSelf indexOfTrackID:trackID inList:strongSelf.musicList];
        if (currentIndex == NSNotFound) {
            [strongSelf.tableView reloadData];
            return;
        }

        PlayHistoryModel *historyModel = [PlayHistoryModel shared];
        BOOL success = [historyModel deleteHistory:trackID.integerValue];
        if (success) {
            NSIndexPath *currentIndexPath = [NSIndexPath indexPathForRow:currentIndex inSection:0];
            [strongSelf.musicList removeObjectAtIndex:currentIndex];
            [strongSelf.tableView deleteRowsAtIndexPaths:@[currentIndexPath]
                                        withRowAnimation:UITableViewRowAnimationFade];
            NSLog(@"删除历史记录成功: %@", track.trackName);
        } else {
            NSLog(@"删除历史记录失败");
        }
    };
    
    return cell;
}

#pragma mark - UITableViewDelegate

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
    
    // 设置播放列表
    MusiclistManager *list = [MusiclistManager sharedManager];
    list.playlist = self.musicList;
    list.currentIndex = indexPath.row;
    
    // 播放选中的歌曲
    [[PlayerManager sharedManager] playTrack:track];
    
    // 更新底部播放栏
    MusicBarView *bar = [MusicBarView sharedInstance];
    [bar updateWithTrack:track.trackName artist:track.artist imageURL:track.imageURL];
    bar.hidden = NO;
    
    // 跳转到播放器页面
    PlayerViewController *playerVC = [[PlayerViewController alloc] init];
    playerVC.trackModel = track;
    playerVC.fromMusicBar = NO;
    [self.navigationController pushViewController:playerVC animated:YES];
}

#pragma mark - 批量删除（可选功能）
- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath {
    return YES; // 允许编辑（左滑删除）
}

- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath {
    if (editingStyle == UITableViewCellEditingStyleDelete) {
        TrackModel *track = self.musicList[indexPath.row];
        NSUInteger currentIndex = [self indexOfTrackID:track.trackID inList:self.musicList];
        if (currentIndex == NSNotFound) {
            [tableView reloadData];
            return;
        }

        PlayHistoryModel *historyModel = [PlayHistoryModel shared];
        BOOL success = [historyModel deleteHistory:track.trackID.integerValue];

        if (success) {
            NSIndexPath *currentIndexPath = [NSIndexPath indexPathForRow:currentIndex inSection:0];
            [self.musicList removeObjectAtIndex:currentIndex];
            [tableView deleteRowsAtIndexPaths:@[currentIndexPath] withRowAnimation:UITableViewRowAnimationFade];
        }
    }
}

#pragma mark - 内存管理

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
