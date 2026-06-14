//
//  LocalMusicListViewController.m
//  myMusicApp
//
//  Created by mac on 2026/3/4.
//

#import "LocalMusicListViewController.h"
#import "TrackModel.h"
#import "LocalMusicTableViewCell.h"
#import "PlayerViewController.h"
#import "MusiclistManager.h"
#import "PlayerManager.h"
#import "MusicBarView.h"
#import "DownloadMusicModel.h"
#import <Masonry/Masonry.h>

@interface LocalMusicListViewController () <UITableViewDelegate, UITableViewDataSource>

@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) NSMutableArray *musicList;

@end

@implementation LocalMusicListViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title = @"本地音乐";
    self.view.backgroundColor = [UIColor blackColor];
    
    self.navigationController.navigationBar.barTintColor = [UIColor blackColor];
    self.navigationController.navigationBar.tintColor = [UIColor whiteColor];
    self.navigationController.navigationBar.titleTextAttributes = @{NSForegroundColorAttributeName: [UIColor whiteColor]};
    
    UIBarButtonItem *backItem = [[UIBarButtonItem alloc] init];
    backItem.title = @"返回";
    self.navigationItem.backBarButtonItem = backItem;
    
    self.musicList = [NSMutableArray arrayWithArray:self.localMusicList];

    [self setupCustomBackButton];
    [self setupTableView];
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
    [self.tableView registerClass:[LocalMusicTableViewCell class] forCellReuseIdentifier:@"LocalCell"];
    [self.view addSubview:self.tableView];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.musicList.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    LocalMusicTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"LocalCell" forIndexPath:indexPath];
    TrackModel *track = self.musicList[indexPath.row];
    [cell configureWithTrack:track];
    
    __weak typeof(self) weakSelf = self;
    cell.deleteBlock = ^{
        NSString *trackID = track.trackID;
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"提示" message:@"确定删除这首本地歌曲吗？" preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
        [alert addAction:[UIAlertAction actionWithTitle:@"删除" style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
            __strong typeof(weakSelf) strongSelf = weakSelf;
            if (!strongSelf) return;

            NSUInteger currentIndex = [strongSelf indexOfTrackID:trackID inList:strongSelf.musicList];
            if (currentIndex == NSNotFound) {
                [strongSelf.tableView reloadData];
                return;
            }

            [[DownloadMusicModel shared] removeDownload:trackID.integerValue];
            NSIndexPath *currentIndexPath = [NSIndexPath indexPathForRow:currentIndex inSection:0];
            [strongSelf.musicList removeObjectAtIndex:currentIndex];
            [strongSelf.tableView deleteRowsAtIndexPaths:@[currentIndexPath] withRowAnimation:UITableViewRowAnimationFade];
            [[NSNotificationCenter defaultCenter] postNotificationName:@"DownloadStatusChanged" object:nil];
        }]];
        [weakSelf presentViewController:alert animated:YES completion:nil];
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

@end
