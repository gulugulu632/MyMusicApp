//
//  PlayerViewController.m
//  myMusicApp
//
//  Created by mac on 2025/12/12.
//

#import "PlayerViewController.h"
#import "CommentViewController.h"
#import "MusiclistManager.h"
#import "DownloadMusicModel.h"
#import "FavoriteMusicModel.h"
#import <AVFoundation/AVFoundation.h>
#import <SDWebImage/SDWebImage.h>

@interface PlayerViewController ()<PlayerViewDelegate>

- (void)updateProgressUIWithCurrentPlaybackTime;

@end

@implementation PlayerViewController

#pragma mark - 生命周期
- (void)viewDidLoad {

    [super viewDidLoad];

    self.view.backgroundColor = [UIColor blackColor];

    self.playerView = [[PlayerView alloc] initWithFrame:self.view.bounds];
    self.playerView.delegate = self;
    [self.view addSubview:self.playerView];

    self.playerManager = [PlayerManager sharedManager];
    self.musicBarView = [MusicBarView sharedInstance];

    __weak typeof(self) weakSelf = self;

    [self.playerManager addTimeObserver:^(NSTimeInterval current, NSTimeInterval total) {

        if (!weakSelf || weakSelf.isDraggingSlider) return;

        if (isnan(current) || isinf(current) || current < 0) {
            current = 0;
        }

        if (total <= 0 || isnan(total) || isinf(total)) {
            weakSelf.playerView.slider.value = 0;
            weakSelf.playerView.currentTimeLabel.text = [weakSelf timeStringFromNSTimeInterval:current];
            weakSelf.playerView.totalTimeLabel.text = @"00:00";
            return;
        }

        weakSelf.playerView.slider.value = MIN(MAX(current / total, 0), 1);

        weakSelf.playerView.currentTimeLabel.text =
        [weakSelf timeStringFromNSTimeInterval:current];

        weakSelf.playerView.totalTimeLabel.text =
        [weakSelf timeStringFromNSTimeInterval:total];

    }];

    [self setupPlayer];

    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(trackChanged:)
                                                 name:@"TrackDidPlayNotification"
                                               object:nil];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
    self.musicBarView.hidden = YES;
    [self updateProgressUIWithCurrentPlaybackTime];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    if (self.isMovingFromParentViewController || self.isBeingDismissed || self.navigationController.isBeingDismissed) {
        TrackModel *track = self.playerManager.currentTrack ?: [MusiclistManager sharedManager].currentTrack;
        if (track) {
            [self.musicBarView updateWithTrack:track.trackName
                                        artist:track.artist
                                      imageURL:track.imageURL];
            [self.musicBarView updatePlayBtn:self.playerManager.isPlaying];
            self.musicBarView.hidden = NO;
        }
    }
}

#pragma mark - 初始化播放
- (void)setupPlayer {

    MusiclistManager *listManager = [MusiclistManager sharedManager];

    if (!self.fromMusicBar) {

        if (self.trackModel) {

            NSInteger index = [listManager.playlist indexOfObject:self.trackModel];

            if (index != NSNotFound) {
                listManager.currentIndex = index;
            }

            BOOL isCurrentTrack = NO;
            if (self.playerManager.currentTrack.trackID.length > 0 && self.trackModel.trackID.length > 0) {
                isCurrentTrack = [self.playerManager.currentTrack.trackID isEqualToString:self.trackModel.trackID];
            }

            if (isCurrentTrack && self.playerManager.player.currentItem) {
                [self updateUI:self.playerManager.currentTrack];
                self.playerView.playBtn.selected = self.playerManager.isPlaying;
            } else {
                [self.playerManager playTrack:self.trackModel];
                [self updateUI:self.trackModel];
                self.playerView.playBtn.selected = YES;
            }
        }

    } else {

        TrackModel *currentTrack = self.playerManager.currentTrack ?: listManager.currentTrack ?: self.trackModel;

        if (currentTrack) {

            [self updateUI:currentTrack];

            self.playerView.playBtn.selected =
            self.playerManager.isPlaying;
        }
    }
}

#pragma mark - 更新UI
- (void)updateUI:(TrackModel *)track {

    if (!track) return;

    self.playerView.trackLabel.text = track.trackName ?: @"未知歌曲";
    self.playerView.artistLabel.text = track.artist ?: @"未知歌手";

    if (track.imageURL.length > 0) {

        [self.playerView.coverImageView
         sd_setImageWithURL:[NSURL URLWithString:track.imageURL]
         placeholderImage:[UIImage imageNamed:@"default_cover"]];

    } else {

        self.playerView.coverImageView.image =
        [UIImage imageNamed:@"default_cover"];
    }

    // 更新收藏状态
    BOOL isFavorite =
    [[FavoriteMusicModel shared] isFavorite:track.trackID.integerValue];
    self.playerView.likeBtn.selected = isFavorite;

    // 更新下载状态
    BOOL isDownloaded =
    [[DownloadMusicModel shared] isDownloaded:track.trackID.integerValue];
    self.playerView.downLoadBtn.selected = isDownloaded;

    [self.musicBarView updateWithTrack:track.trackName
                                artist:track.artist
                              imageURL:track.imageURL];

    [self updateProgressUIWithCurrentPlaybackTime];
}

- (void)updateProgressUIWithCurrentPlaybackTime {

    AVPlayerItem *currentItem = self.playerManager.player.currentItem;
    if (!currentItem) return;

    NSTimeInterval current = CMTimeGetSeconds(self.playerManager.player.currentTime);
    NSTimeInterval total = CMTimeGetSeconds(currentItem.duration);

    if (isnan(current) || isinf(current) || current < 0) {
        current = 0;
    }

    if (total <= 0 || isnan(total) || isinf(total)) {
        self.playerView.slider.value = 0;
        self.playerView.currentTimeLabel.text = [self timeStringFromNSTimeInterval:current];
        self.playerView.totalTimeLabel.text = @"00:00";
        return;
    }

    self.playerView.slider.value = MIN(MAX(current / total, 0), 1);
    self.playerView.currentTimeLabel.text = [self timeStringFromNSTimeInterval:current];
    self.playerView.totalTimeLabel.text = [self timeStringFromNSTimeInterval:total];
}

#pragma mark - 收藏
- (void)handleFavoriteTrack:(TrackModel *)track {

    if (!track) return;

    NSInteger trackID = track.trackID.integerValue;

    BOOL isFavorite =
    [[FavoriteMusicModel shared] isFavorite:trackID];

    if (isFavorite) {

        [[FavoriteMusicModel shared] removeFavorite:trackID];
        NSLog(@"取消收藏: %@", track.trackName);

    } else {

        [[FavoriteMusicModel shared]
         addFavoriteWithTrackID:trackID
         trackName:track.trackName
         artist:track.artist
         imageURL:track.imageURL
         playURL:track.playURL];

        NSLog(@"收藏成功: %@", track.trackName);
    }
    
    // 更新UI状态
    self.playerView.likeBtn.selected = !isFavorite;
}

#pragma mark - 手动下载（点击下载按钮）
- (void)handleDownloadTrack:(TrackModel *)track {

    if (!track) return;

    NSInteger trackID = track.trackID.integerValue;

    BOOL isDownloaded =
    [[DownloadMusicModel shared] isDownloaded:trackID];

    if (isDownloaded) {

        NSLog(@"已下载 %@", track.trackName);
        [self showAlertWithMessage:@"歌曲已下载"];
        return;
    }

    NSString *playURL = track.playURL;
    if (!playURL) return;

    // 显示下载中提示
    [self showLoadingAlert:@"开始下载..."];
    
    // 异步下载
    [self downloadAudioFileAsync:playURL trackID:track.trackID completion:^(NSString *localPath, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            // 先关闭“开始下载...”弹窗，避免叠加多个 UIAlertController
            if (self.loadingAlert) {
                [self.loadingAlert dismissViewControllerAnimated:NO completion:nil];
                self.loadingAlert = nil;
            }
            
            if (error || !localPath) {
                NSLog(@"下载失败: %@", error.localizedDescription ?: @"文件保存失败");
                [self showAlertWithMessage:@"下载失败"];
                return;
            }

            // 记录下载信息到数据库
            BOOL success =
            [[DownloadMusicModel shared]
             addDownloadWithTrackID:trackID
             trackName:track.trackName
             artist:track.artist
             imageURL:track.imageURL
             playURL:playURL
             localFilePath:localPath];

            if (success) {

                NSLog(@"下载成功 %@", track.trackName);
                
                // 更新下载按钮状态
                self.playerView.downLoadBtn.selected = YES;
                
                [self showAlertWithMessage:@"下载成功"];

            } else {

                NSLog(@"下载失败: 数据库记录失败");
                [self showAlertWithMessage:@"下载失败"];
            }
        });
    }];
}

#pragma mark - 异步下载音频文件
- (void)downloadAudioFileAsync:(NSString *)audioURL
                        trackID:(NSString *)trackID
                     completion:(void(^)(NSString *localPath, NSError *error))completion {
    
    if (trackID.length == 0) {
        if (completion) {
            NSError *error = [NSError errorWithDomain:@"com.musicplayer.download"
                                                 code:-4
                                             userInfo:@{NSLocalizedDescriptionKey: @"无效的歌曲ID"}];
            completion(nil, error);
        }
        return;
    }
    
    NSString *filePath = [self getLocalFilePath:trackID];
    
    // 如果文件已存在，直接返回
    if ([[NSFileManager defaultManager] fileExistsAtPath:filePath]) {
        completion(filePath, nil);
        return;
    }
    
    // 情况 1：audioURL 为网络地址（http/https），走网络下载
    NSString *urlString = audioURL ?: @"";
    if ([urlString hasPrefix:@"http://"] || [urlString hasPrefix:@"https://"]) {
        // 与播放器保持一致：强制使用 https 避免 ATS 问题
        if ([urlString hasPrefix:@"http://"]) {
            urlString = [urlString stringByReplacingOccurrencesOfString:@"http://"
                                                             withString:@"https://"];
        }
        
        NSURL *url = [NSURL URLWithString:urlString];
        if (!url) {
            NSError *error = [NSError errorWithDomain:@"com.musicplayer.download"
                                                 code:-1
                                             userInfo:@{NSLocalizedDescriptionKey: @"无效的URL"}];
            completion(nil, error);
            return;
        }
        
        NSURLSessionDownloadTask *downloadTask = [[NSURLSession sharedSession] downloadTaskWithURL:url completionHandler:^(NSURL * _Nullable location, NSURLResponse * _Nullable response, NSError * _Nullable error) {
            if (error) {
                completion(nil, error);
                return;
            }

            if (![response isKindOfClass:[NSHTTPURLResponse class]]) {
                NSError *responseError = [NSError errorWithDomain:@"com.musicplayer.download"
                                                             code:-6
                                                         userInfo:@{NSLocalizedDescriptionKey: @"响应无效"}];
                completion(nil, responseError);
                return;
            }

            NSHTTPURLResponse *httpResponse = (NSHTTPURLResponse *)response;
            if (httpResponse.statusCode < 200 || httpResponse.statusCode >= 300) {
                NSError *statusError = [NSError errorWithDomain:@"com.musicplayer.download"
                                                           code:httpResponse.statusCode
                                                       userInfo:@{NSLocalizedDescriptionKey: @"音频请求失败"}];
                completion(nil, statusError);
                return;
            }

            NSString *MIMEType = httpResponse.MIMEType.lowercaseString ?: @"";
            BOOL isAudio = [MIMEType hasPrefix:@"audio/"] ||
            [MIMEType isEqualToString:@"application/octet-stream"] ||
            MIMEType.length == 0;
            if (!isAudio || [MIMEType isEqualToString:@"text/html"] || [MIMEType isEqualToString:@"application/json"]) {
                NSError *typeError = [NSError errorWithDomain:@"com.musicplayer.download"
                                                         code:-7
                                                     userInfo:@{NSLocalizedDescriptionKey: @"音频格式无效"}];
                completion(nil, typeError);
                return;
            }

            if (!location) {
                NSError *emptyError = [NSError errorWithDomain:@"com.musicplayer.download"
                                                          code:-3
                                                      userInfo:@{NSLocalizedDescriptionKey: @"数据为空"}];
                completion(nil, emptyError);
                return;
            }

            NSFileManager *fileManager = NSFileManager.defaultManager;
            NSString *partPath = [filePath stringByAppendingString:@".part"];
            [fileManager removeItemAtPath:partPath error:nil];
            [fileManager removeItemAtPath:filePath error:nil];

            NSError *moveError = nil;
            BOOL moved = [fileManager moveItemAtURL:location toURL:[NSURL fileURLWithPath:partPath] error:&moveError];
            if (!moved) {
                completion(nil, moveError ?: [NSError errorWithDomain:@"com.musicplayer.download"
                                                                  code:-2
                                                              userInfo:@{NSLocalizedDescriptionKey: @"文件保存失败"}]);
                return;
            }

            NSDictionary *attributes = [fileManager attributesOfItemAtPath:partPath error:nil];
            if (attributes.fileSize <= 0) {
                [fileManager removeItemAtPath:partPath error:nil];
                NSError *emptyError = [NSError errorWithDomain:@"com.musicplayer.download"
                                                          code:-3
                                                      userInfo:@{NSLocalizedDescriptionKey: @"数据为空"}];
                completion(nil, emptyError);
                return;
            }

            NSError *renameError = nil;
            BOOL renamed = [fileManager moveItemAtPath:partPath toPath:filePath error:&renameError];
            if (renamed) {
                NSLog(@"文件保存成功: %@", filePath);
                completion(filePath, nil);
            } else {
                [fileManager removeItemAtPath:partPath error:nil];
                completion(nil, renameError ?: [NSError errorWithDomain:@"com.musicplayer.download"
                                                                   code:-2
                                                               userInfo:@{NSLocalizedDescriptionKey: @"文件保存失败"}]);
            }
        }];

        [downloadTask resume];
        return;
    }
    
    // 情况 2：audioURL 为本地缓存路径（例如 Caches/MusicCache/...）
    if (audioURL.length > 0 &&
        [[NSFileManager defaultManager] fileExistsAtPath:audioURL]) {
        
        NSError *copyError = nil;
        BOOL success = [[NSFileManager defaultManager] copyItemAtPath:audioURL
                                                               toPath:filePath
                                                                error:&copyError];
        if (success) {
            NSLog(@"从缓存拷贝到本地下载目录成功: %@", filePath);
            completion(filePath, nil);
        } else {
            NSLog(@"从缓存拷贝失败: %@", copyError.localizedDescription);
            completion(nil, copyError ?: [NSError errorWithDomain:@"com.musicplayer.download"
                                                             code:-5
                                                         userInfo:@{NSLocalizedDescriptionKey: @"从缓存拷贝失败"}]);
        }
        return;
    }
    
    // 兜底：既不是网络URL，也不是有效本地路径
    NSError *error = [NSError errorWithDomain:@"com.musicplayer.download"
                                         code:-1
                                     userInfo:@{NSLocalizedDescriptionKey: @"无效的音频地址"}];
    completion(nil, error);
}

#pragma mark - 提示弹窗
- (void)showAlertWithMessage:(NSString *)message {
    
    UIAlertController *alert =
    [UIAlertController alertControllerWithTitle:nil
                                        message:message
                                 preferredStyle:UIAlertControllerStyleAlert];
    
    [self presentViewController:alert animated:YES completion:^{
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [alert dismissViewControllerAnimated:YES completion:nil];
        });
    }];
}

- (void)showLoadingAlert:(NSString *)message {
    // 避免重复弹出多个“开始下载...”弹窗
    if (self.loadingAlert) {
        [self.loadingAlert dismissViewControllerAnimated:NO completion:nil];
        self.loadingAlert = nil;
    }
    
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:nil
                                                                   message:message
                                                            preferredStyle:UIAlertControllerStyleAlert];
    self.loadingAlert = alert;
    [self presentViewController:alert animated:YES completion:nil];
}

#pragma mark - 返回
- (void)playerViewDidTapBack:(PlayerView *)playerView {
    if (self.navigationController.viewControllers.count > 1) {
        [self.navigationController popViewControllerAnimated:YES];
    } else if (self.presentingViewController || self.navigationController.presentingViewController) {
        [self dismissViewControllerAnimated:YES completion:nil];
    }
}

#pragma mark - 点击收藏
- (void)playerViewDidTapLike:(PlayerView *)playerView {

    TrackModel *track =
    [MusiclistManager sharedManager].currentTrack;

    [self handleFavoriteTrack:track];
}

#pragma mark - 点击下载
- (void)playerViewDidTapDownload:(PlayerView *)playerView {

    TrackModel *track =
    [MusiclistManager sharedManager].currentTrack;

    [self handleDownloadTrack:track];
}

#pragma mark - 评论
- (void)playerViewDidTapComment:(PlayerView *)playerView {

    TrackModel *track =
    [MusiclistManager sharedManager].currentTrack;

    if (!track) return;

    CommentViewController *vc =
    [[CommentViewController alloc]
     initWithMusicId:[track.trackID integerValue]];

    [self.navigationController pushViewController:vc animated:YES];
}

#pragma mark - 播放控制
- (void)playerViewDidTapPlay:(PlayerView *)playerView {

    if (self.playerManager.isPlaying) {

        [self.playerManager pause];

    } else {

        [self.playerManager play];
    }

    playerView.playBtn.selected =
    self.playerManager.isPlaying;
}

- (void)playerViewDidTapPrev:(PlayerView *)playerView {

    [[PlayerManager sharedManager] prev];
}

- (void)playerViewDidTapNext:(PlayerView *)playerView {

    [[PlayerManager sharedManager] next];
}

#pragma mark - Slider
- (void)playerViewDidBeginDrag {

    self.isDraggingSlider = YES;
}

- (void)playerViewDidEndDrag:(float)value {

    self.isDraggingSlider = NO;

    [self.playerManager seekTo:value];
}

- (void)playerView:(PlayerView *)playerView didSlideTo:(float)value {

    if (self.isDraggingSlider) return;

    [self.playerManager seekTo:value];
}

#pragma mark - 本地路径（区分缓存和下载）
- (NSString *)getLocalFilePath:(NSString *)trackID {
    // 下载的文件放在Documents目录（永久保存）
    NSString *doc = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    NSString *downloadDir = [doc stringByAppendingPathComponent:@"Downloads"];
    
    if (![[NSFileManager defaultManager] fileExistsAtPath:downloadDir]) {
        [[NSFileManager defaultManager] createDirectoryAtPath:downloadDir
                                  withIntermediateDirectories:YES
                                                   attributes:nil
                                                        error:nil];
    }
    
    return [downloadDir stringByAppendingPathComponent:
            [NSString stringWithFormat:@"%@.mp3", trackID]];
}

#pragma mark - 时间格式
- (NSString *)timeStringFromNSTimeInterval:(NSTimeInterval)duration {

    NSInteger totalSeconds = (NSInteger)duration;

    NSInteger minutes = totalSeconds / 60;
    NSInteger seconds = totalSeconds % 60;

    return [NSString stringWithFormat:@"%02ld:%02ld",
            (long)minutes,
            (long)seconds];
}

#pragma mark - 切歌通知
- (void)trackChanged:(NSNotification *)notification {

    TrackModel *track = notification.object;
    [self updateUI:track];
}

#pragma mark - 释放
- (void)dealloc {

    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
