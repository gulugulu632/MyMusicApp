//
//  SceneDelegate.m
//  myMusicApp
//
//  Created by mac on 2025/12/10.
//

#import "SceneDelegate.h"
#import "HomeViewController.h"
#import "SearchViewController.h"
#import "MyViewController.h"
#import "LoginViewController.h"
#import "MusicBarView.h"
#import "PlayerViewController.h"
#import "PlayerManager.h"
#import "MusiclistManager.h"
#import "LoginManager.h"

@interface SceneDelegate ()

@end

@implementation SceneDelegate

- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)connectionOptions {
    UIWindowScene *windowScene = (UIWindowScene*)scene;
    self.window = [[UIWindow alloc] initWithWindowScene:windowScene];
    
    UITabBarController *tabBarController = [self createMainTabBar];

    self.window.rootViewController = tabBarController;
    [self.window makeKeyAndVisible];

    [[LoginManager sharedManager] guestLogin:^(BOOL success, NSString *msg) {
        NSLog(@"游客登录结果: %@", msg);
    }];
    
    MusicBarView *musicBarView = [MusicBarView sharedInstance];
    musicBarView.hidden = YES;
    [self.window addSubview:musicBarView];
    musicBarView.tapBlock = ^{
        [MusicBarView jumpToPlayer];
    };
    musicBarView.playBlock = ^{
        PlayerManager *playerManager = [PlayerManager sharedManager];
        if (playerManager.isPlaying) {
            [playerManager pause];
        } else {
            [playerManager play];
        }
    };
}

- (void)showPlayer {
    UITabBarController *tabBar = (UITabBarController *)self.window.rootViewController;
    UINavigationController *currentNav = (UINavigationController *)tabBar.selectedViewController;
    if (!currentNav || [currentNav.topViewController isKindOfClass:[PlayerViewController class]]) {
        return;
    }
    
    TrackModel *currentTrack = [[MusiclistManager sharedManager] currentTrack];
    if (!currentTrack && ![PlayerManager sharedManager].currentTrack) {
        return;
    }
    
    PlayerViewController *playerVC = [[PlayerViewController alloc] init];
    playerVC.trackModel = currentTrack ?: [PlayerManager sharedManager].currentTrack;
    playerVC.fromMusicBar = YES;
    [currentNav pushViewController:playerVC animated:YES];
}

- (UITabBarController *)createMainTabBar {
    HomeViewController *homeVC = [[HomeViewController alloc] init];
    homeVC.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"Home" image:[UIImage imageNamed:@"Home.png"] tag:0];
    UINavigationController *homeNav = [[UINavigationController alloc] initWithRootViewController:homeVC];
    SearchViewController *searchVC = [[SearchViewController alloc] init];
    searchVC.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"Search" image:[UIImage imageNamed:@"Search.png"] tag:1];
    UINavigationController *searchNav = [[UINavigationController alloc] initWithRootViewController:searchVC];
    MyViewController *myVC = [[MyViewController alloc] init];
    myVC.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"My" image:[UIImage imageNamed:@"My.png"] tag:2];
    UINavigationController *myNav = [[UINavigationController alloc]initWithRootViewController:myVC];
    
    UITabBarController *tabBarController = [[UITabBarController alloc] init];
    tabBarController.viewControllers = @[homeNav, searchNav, myNav];
    tabBarController.tabBar.tintColor = [UIColor whiteColor];
    
    // iOS15+默认UITabBar使用模糊背景
    UITabBarAppearance *appearance = [[UITabBarAppearance alloc] init];
    [appearance configureWithOpaqueBackground];
    appearance.backgroundColor = [UIColor blackColor];
    tabBarController.tabBar.standardAppearance = appearance;
    tabBarController.tabBar.scrollEdgeAppearance = appearance;
    
    return tabBarController;
}

- (void)sceneDidDisconnect:(UIScene *)scene {
    // Called as the scene is being released by the system.
    // This occurs shortly after the scene enters the background, or when its session is discarded.
    // Release any resources associated with this scene that can be re-created the next time the scene connects.
    // The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
}


- (void)sceneDidBecomeActive:(UIScene *)scene {
    // Called when the scene has moved from an inactive state to an active state.
    // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
}


- (void)sceneWillResignActive:(UIScene *)scene {
    // Called when the scene will move from an active state to an inactive state.
    // This may occur due to temporary interruptions (ex. an incoming phone call).
}


- (void)sceneWillEnterForeground:(UIScene *)scene {
    // Called as the scene transitions from the background to the foreground.
    // Use this method to undo the changes made on entering the background.
}


- (void)sceneDidEnterBackground:(UIScene *)scene {
    // Called as the scene transitions from the foreground to the background.
    // Use this method to save data, release shared resources, and store enough scene-specific state information
    // to restore the scene back to its current state.
}


@end
