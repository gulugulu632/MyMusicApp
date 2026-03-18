//
//  PlaylistDetailViewController.m
//  myMusicApp
//
//  Created by mac on 2025/12/15.
//

#import "PlaylistDetailViewController.h"
#import "PlaylistDetailTableViewCell.h"
#import "PlayerViewController.h"
#import "MusicBarView.h"
#import "MusiclistManager.h"
#import "PlayerManager.h"
#import "PlaylistFavoriteModel.h"
#import <SDWebImage/SDWebImage.h>

@interface PlaylistDetailViewController ()<UITableViewDelegate, UITableViewDataSource>

@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, assign) BOOL isFavoritePlaylist;

@end

@implementation PlaylistDetailViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.navigationController.navigationBarHidden = YES;
    
    self.tableView = [[UITableView alloc] initWithFrame:self.view.bounds];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    self.tableView.backgroundColor = [UIColor blackColor];
    [self.view addSubview:self.tableView];
    [self.tableView registerClass:[PlaylistDetailTableViewCell class] forCellReuseIdentifier:@"trackCell"];
    
    __weak typeof(self) weakSelf = self;

    [MusicBarView sharedInstance].tapBlock = ^{
        if ([weakSelf.navigationController.topViewController isKindOfClass:[PlayerViewController class]]) {
            return;
        }

        PlayerViewController *playerVC = [[PlayerViewController alloc] init];
        playerVC.trackModel = [PlayerManager sharedManager].currentTrack;
        playerVC.fromMusicBar = YES;
        [weakSelf.navigationController pushViewController:playerVC animated:YES];
    };
}

- (void)loadDataWithType:(DetailType)type ID:(NSString *)ID {
    if (!ID) {
        return;
    }

    self.detailType = type;
    self.ID = ID;

    switch (type) {
        case DetailTypePlaylist:
            [self fetchPlaylistDetail];
            break;

        case DetailTypeAlbum:
            [self fetchAlbumDetail];
            break;

        case DetailTypeArtist:
            [self fetchArtistDetail];
            break;
    }
}

- (void)fetchPlaylistDetail {
    PlaylistManager *manager = [PlaylistManager sharedManager];
    
    [manager getPlaylistDetailWithID:self.ID completion:^(PlaylistModel *playlist, NSArray<TrackModel *> *tracks, NSError *error) {
        
        if (error && error.code == -460) {
            UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"提示" message:@"当前网络环境被风控，无法播放，请稍后再试" preferredStyle:UIAlertControllerStyleAlert];
            
            UIAlertAction *ok = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                [self.navigationController popViewControllerAnimated:YES];
            }];
            
            [alert addAction:ok];
            
            dispatch_async(dispatch_get_main_queue(), ^{
                [self presentViewController:alert animated:YES completion:nil];
            });
            
            return;
        }
        
        if (!playlist || tracks.count == 0) {
            
            UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"提示" message:@"该歌单无法播放" preferredStyle:UIAlertControllerStyleAlert];
            
            UIAlertAction *ok = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                [self.navigationController popViewControllerAnimated:YES];
            }];
            
            [alert addAction:ok];
            
            dispatch_async(dispatch_get_main_queue(), ^{
                [self presentViewController:alert animated:YES completion:nil];
            });
            
            return;
        }
        
        self.playlistModel = playlist;
        self.tracks = tracks;
        self.isFavoritePlaylist = [[PlaylistFavoriteModel shared] isFavoritePlaylist:playlist.playlistID];
        
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.tableView reloadData];
        });
    }];
}

- (void)fetchAlbumDetail {
    NSLog(@"开始获取专辑详情，ID: %@", self.ID);
    
    AlbumManager *manager = [AlbumManager sharedManager];
    
    [manager getAlbumDetailWithID:self.ID completion:^(PlaylistModel *playlist, NSArray<TrackModel *> *tracks, NSError *error) {
        
        dispatch_async(dispatch_get_main_queue(), ^{
            if (error) {
                NSLog(@"专辑详情错误: %@", error.localizedDescription);
                UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"提示" message:error.localizedDescription ?: @"获取专辑信息失败" preferredStyle:UIAlertControllerStyleAlert];
                
                UIAlertAction *ok = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                    [self.navigationController popViewControllerAnimated:YES];
                }];
                
                [alert addAction:ok];
                [self presentViewController:alert animated:YES completion:nil];
                return;
            }
            
            self.playlistModel = playlist;
            if (tracks && tracks.count > 0) {
                self.tracks = tracks;
            } else {
                self.tracks = @[];
            }
            
            NSLog(@"专辑信息已设置: %@, 歌曲数: %lu", playlist.playlistName, (unsigned long)self.tracks.count);
            
            [self.tableView reloadData];
        });
    }];
}

- (void)fetchArtistDetail {
    NSLog(@"开始获取歌手详情，ID: %@", self.ID);
    
    ArtistManager *manager = [ArtistManager sharedManager];
    [manager getArtistTopSongsWithID:self.ID completion:^(PlaylistModel *playlist, NSArray<TrackModel *> *tracks, NSError *error) {
        
        dispatch_async(dispatch_get_main_queue(), ^{
            if (error) {
                NSLog(@"歌手详情错误: %@", error.localizedDescription);
                UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"提示" message:@"获取歌手信息失败" preferredStyle:UIAlertControllerStyleAlert];
                
                UIAlertAction *ok = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                    [self.navigationController popViewControllerAnimated:YES];
                }];
                
                [alert addAction:ok];
                [self presentViewController:alert animated:YES completion:nil];
                return;
            }
            
            if (!playlist || tracks.count == 0) {
                UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"提示" message:@"该歌手暂无歌曲" preferredStyle:UIAlertControllerStyleAlert];
                
                UIAlertAction *ok = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                    [self.navigationController popViewControllerAnimated:YES];
                }];
                
                [alert addAction:ok];
                [self presentViewController:alert animated:YES completion:nil];
                return;
            }
            
            self.playlistModel = playlist;
            self.tracks = tracks;
            
            NSLog(@"歌手信息已设置: %@, 歌曲数: %lu", playlist.playlistName, (unsigned long)tracks.count);
            
            [self.tableView reloadData];
        });
    }];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    PlaylistDetailTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"trackCell" forIndexPath:indexPath];
    [cell configureWithPlaylistModel:self.playlistModel];
    [cell configureWithTracks:self.tracks];
    cell.backgroundColor = [UIColor blackColor];
    cell.favoriteButton.selected = self.isFavoritePlaylist;
    
    __weak typeof(self) weakSelf = self;
    cell.tapTrackTableViewBlock = ^(TrackModel *model) {
        [weakSelf playTrack:model];
    };
    cell.tapReturnBtnBlock = ^(PlaylistDetailTableViewCell *tableViewCell) {
        [weakSelf.navigationController popViewControllerAnimated:YES];
    };
    cell.tapFavoriteButtonBlock = ^(PlaylistDetailTableViewCell *tableViewCell) {
        [weakSelf toggleFavoritePlaylist];
    };
    
    return cell;
}

- (void)toggleFavoritePlaylist {
    if (!self.playlistModel || self.playlistModel.playlistID.length == 0) {
        return;
    }
    
    PlaylistFavoriteModel *favModel = [PlaylistFavoriteModel shared];
    if (self.isFavoritePlaylist) {
        [favModel removeFavoritePlaylist:self.playlistModel.playlistID];
        self.isFavoritePlaylist = NO;
    } else {
        [favModel addFavoritePlaylistWithID:self.playlistModel.playlistID
                                       name:self.playlistModel.playlistName
                                   imageURL:self.playlistModel.imageURL
                                description:self.playlistModel.playlistDescription];
        self.isFavoritePlaylist = YES;
    }
    
    // 刷新头部 cell 的收藏按钮状态
    [self.tableView reloadData];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    CGFloat imageHeight = 200;
    NSString *desc = @"";
    if (self.playlistModel && [self.playlistModel.playlistDescription isKindOfClass:[NSString class]]) {
        desc = self.playlistModel.playlistDescription;
    }
    if (!desc || desc.length == 0) {
        desc = @"暂无歌单介绍";
    }
    CGFloat descHeight = [self heightForDescription:desc];
    CGFloat collectionHeight = self.tracks.count * 80;
    if (self.tracks.count == 0) {
        collectionHeight = 0;
    }
    CGFloat padding = 5 + 10 + 10 + 10;
    return imageHeight + descHeight + collectionHeight + padding;
}

- (CGFloat)heightForDescription:(NSString *)text {
    if (![text isKindOfClass:[NSString class]] || text.length == 0) {
        return 20;
    }
    CGFloat maxWidth = [UIScreen mainScreen].bounds.size.width - 20;
    CGRect rect = [text boundingRectWithSize:CGSizeMake(maxWidth, CGFLOAT_MAX) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName: [UIFont boldSystemFontOfSize:14]} context:nil];
    return ceil(rect.size.height);
}

- (void)playTrack:(TrackModel *)model {
    if (!model) {
        return;
    }
    
    NSLog(@"播放歌曲: %@ - %@", model.trackName, model.artist);
    
    MusiclistManager *list = [MusiclistManager sharedManager];
    if (self.tracks && self.tracks.count > 0) {
        list.playlist = self.tracks;
        list.currentIndex = [self.tracks indexOfObject:model];
    }
    
    PlayerManager *player = [PlayerManager sharedManager];
    [player playTrack:model];
    
    MusicBarView *bar = [MusicBarView sharedInstance];
    [bar updateWithTrack:model.trackName artist:model.artist imageURL:model.imageURL];
    bar.hidden = NO;
    
    PlayerViewController *playerVC = [[PlayerViewController alloc] init];
    playerVC.trackModel = model;
    playerVC.fromMusicBar = NO;
    [self.navigationController pushViewController:playerVC animated:YES];
}

@end
