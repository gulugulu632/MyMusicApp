//
//  MusicBarView.m
//  myMusicApp
//
//  Created by mac on 2025/12/12.
//

#import "MusicBarView.h"
#import "PlayerManager.h"
#import "MusiclistManager.h"
#import "PlayerViewController.h"
#import <Masonry/Masonry.h>
#import <SDWebImage/SDWebImage.h>

@implementation MusicBarView

+ (instancetype)sharedInstance {
    static MusicBarView *sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        
        CGFloat screenWidth = UIScreen.mainScreen.bounds.size.width;
        CGFloat screenHeight = UIScreen.mainScreen.bounds.size.height;
        
        sharedInstance = [[self alloc] initWithFrame:CGRectMake(0, screenHeight - 133, screenWidth, 50)];
        sharedInstance.backgroundColor = [UIColor colorWithWhite:0.2 alpha:0.9];
        sharedInstance.layer.cornerRadius = 10;
        sharedInstance.layer.masksToBounds = YES;
        sharedInstance.hidden = YES;

        [sharedInstance setupUI];
        [sharedInstance setupTapGesture];
        [sharedInstance setupNotification];
        
        __weak typeof(sharedInstance) weakBar = sharedInstance;
        sharedInstance.playBlock = ^{
            PlayerManager *player = [PlayerManager sharedManager];
            if (player.isPlaying) {
                [player pause];
            } else {
                [player play];
            }
            [weakBar updatePlayBtn:player.isPlaying];
        };
        sharedInstance.tapBlock = ^{
            [MusicBarView jumpToPlayer];
        };
    });
    return sharedInstance;
}


+ (void)jumpToPlayer {
    UIViewController *topVC = [self getTopViewController];
    if (!topVC || [topVC isKindOfClass:[PlayerViewController class]] || [topVC isKindOfClass:[UIAlertController class]]) {
        return;
    }

    UINavigationController *navigationController = topVC.navigationController ?: [self selectedNavigationController];
    if (!navigationController || [navigationController.topViewController isKindOfClass:[PlayerViewController class]]) {
        return;
    }

    PlayerManager *playerManager = [PlayerManager sharedManager];
    MusiclistManager *listManager = [MusiclistManager sharedManager];
    TrackModel *track = playerManager.currentTrack ?: listManager.currentTrack;
    if (!track) {
        return;
    }

    PlayerViewController *playerVC = [[PlayerViewController alloc] init];
    playerVC.trackModel = track;
    playerVC.fromMusicBar = YES;
    [navigationController pushViewController:playerVC animated:YES];
}

+ (UINavigationController *)selectedNavigationController {
    UIViewController *rootVC = [self keyWindow].rootViewController;
    if (![rootVC isKindOfClass:[UITabBarController class]]) {
        return nil;
    }

    UIViewController *selectedVC = ((UITabBarController *)rootVC).selectedViewController;
    if ([selectedVC isKindOfClass:[UINavigationController class]]) {
        return (UINavigationController *)selectedVC;
    }
    return selectedVC.navigationController;
}

+ (UIWindow *)keyWindow {
    UIWindow *keyWindow = nil;
    for (UIWindowScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (scene.activationState == UISceneActivationStateForegroundActive) {
            for (UIWindow *window in scene.windows) {
                if (window.isKeyWindow) {
                    keyWindow = window;
                    break;
                }
            }
        }
    }

    return keyWindow ?: UIApplication.sharedApplication.keyWindow;
}

+ (UIViewController *)getTopViewController {
    UIWindow *keyWindow = [self keyWindow];
    UIViewController *rootVC = keyWindow.rootViewController;
    return [self findTopFrom:rootVC];
}

+ (UIViewController *)findTopFrom:(UIViewController *)vc {
    
    if (!vc) return nil;
    
    if ([vc isKindOfClass:[UITabBarController class]]) {
        UITabBarController *tab = (UITabBarController *)vc;
        return [self findTopFrom:tab.selectedViewController];
    }
    
    if ([vc isKindOfClass:[UINavigationController class]]) {
        UINavigationController *nav = (UINavigationController *)vc;
        return [self findTopFrom:nav.topViewController];
    }
    
    if (vc.presentedViewController) {
        return [self findTopFrom:vc.presentedViewController];
    }
    
    return vc;
}

- (void)setupUI {
    
    self.coverImageView = [[UIImageView alloc] init];
    self.coverImageView.layer.cornerRadius = 5;
    self.coverImageView.layer.masksToBounds = YES;
    self.coverImageView.contentMode = UIViewContentModeScaleAspectFill;
    [self addSubview:self.coverImageView];
    
    self.musicLabel = [[UILabel alloc] init];
    self.musicLabel.font = [UIFont boldSystemFontOfSize:14];
    self.musicLabel.textColor = UIColor.whiteColor;
    self.musicLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    [self addSubview:self.musicLabel];
    
    self.artistLabel = [[UILabel alloc] init];
    self.artistLabel.font = [UIFont systemFontOfSize:12];
    self.artistLabel.textColor = UIColor.lightGrayColor;
    self.artistLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    [self addSubview:self.artistLabel];
    
    self.playBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.playBtn setImage:[[UIImage imageNamed:@"Play"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
    [self.playBtn setImage:[[UIImage imageNamed:@"Pause"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateSelected];
    [self.playBtn addTarget:self action:@selector(pressPlayBtn:) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:self.playBtn];
    
    [self.coverImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self).offset(10);
        make.centerY.equalTo(self);
        make.width.height.mas_equalTo(40);
    }];
    
    [self.musicLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.coverImageView.mas_right).offset(10);
        make.top.equalTo(self.coverImageView).offset(2);
        make.right.equalTo(self.playBtn.mas_left).offset(-10);
    }];
    
    [self.artistLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.coverImageView.mas_right).offset(10);
        make.bottom.equalTo(self.coverImageView).offset(-2);
        make.right.equalTo(self.playBtn.mas_left).offset(-10);
    }];
    
    [self.playBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self);
        make.right.equalTo(self).offset(-10);
        make.width.height.mas_equalTo(30);
    }];
}

- (void)updateWithTrack:(NSString *)trackName
                 artist:(NSString *)artist
               imageURL:(NSString *)imageURL {
    
    dispatch_async(dispatch_get_main_queue(), ^{
        
        self.musicLabel.text = trackName.length ? trackName : @"未知歌曲";
        self.artistLabel.text = artist.length ? artist : @"未知歌手";
        
        if (imageURL.length) {
            [self.coverImageView sd_setImageWithURL:[NSURL URLWithString:imageURL]
                                   placeholderImage:[UIImage imageNamed:@"default_cover"]];
        } else {
            self.coverImageView.image = [UIImage imageNamed:@"default_cover"];
        }
        
        self.playBtn.selected = [PlayerManager sharedManager].isPlaying;
    });
}

- (void)updatePlayBtn:(BOOL)isPlaying {
    dispatch_async(dispatch_get_main_queue(), ^{
        self.playBtn.selected = isPlaying;
    });
}

- (void)updatePlayState {
    PlayerManager *playerManager = [PlayerManager sharedManager];
    
    if (!playerManager.currentTrack) return;
    
    TrackModel *track = playerManager.currentTrack;
    
    [self updateWithTrack:track.trackName
                   artist:track.artist
                 imageURL:track.imageURL];
}

#pragma mark - Actions

- (void)pressPlayBtn:(UIButton *)btn {
    if (self.playBlock) {
        self.playBlock();
    }
}

- (void)setupTapGesture {
    UITapGestureRecognizer *tap =
    [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(pressTap)];
    [self addGestureRecognizer:tap];
}

- (void)pressTap {
    if (self.tapBlock) {
        self.tapBlock();
    }
}

- (void)setupNotification {
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(updatePlayState) name:@"PlayerStateChanged" object:nil];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
