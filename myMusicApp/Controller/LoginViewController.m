//
//  LoginViewController.m
//  myMusicApp
//
//  Created by mac on 2026/2/21.
//

#import "LoginViewController.h"
#import "HomeViewController.h"
#import "SearchViewController.h"
#import "MyViewController.h"
#import "LoginManager.h"

@interface LoginViewController ()

@end

@implementation LoginViewController

- (void)viewDidLoad {
    [super viewDidLoad];

    self.loginView = [[LoginView alloc] initWithFrame:self.view.bounds];
    [self.view addSubview:self.loginView];

    [self.loginView.sendButton addTarget:self action:@selector(sendCode) forControlEvents:UIControlEventTouchUpInside];
    [self.loginView.loginButton addTarget:self action:@selector(login) forControlEvents:UIControlEventTouchUpInside];
}

- (void)sendCode {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:nil message:@"当前只支持游客模式" preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"知道了" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)login {
    [[LoginManager sharedManager] guestLogin:^(BOOL success, NSString *msg) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (success) {
                if (self.navigationController.viewControllers.count > 1) {
                    [self.navigationController popViewControllerAnimated:YES];
                } else {
                    [self dismissViewControllerAnimated:YES completion:nil];
                }
            } else {
                UIAlertController *alert = [UIAlertController alertControllerWithTitle:nil message:msg ?: @"登录失败" preferredStyle:UIAlertControllerStyleAlert];
                [alert addAction:[UIAlertAction actionWithTitle:@"知道了" style:UIAlertActionStyleDefault handler:nil]];
                [self presentViewController:alert animated:YES completion:nil];
            }
        });
    }];
}

//- (void)enterMainPage {
//    HomeViewController *homeVC = [[HomeViewController alloc] init];
//    UINavigationController *homeNav = [[UINavigationController alloc] initWithRootViewController:homeVC];
//    SearchViewController *searchVC = [[SearchViewController alloc] init];
//    UINavigationController *searchNav = [[UINavigationController alloc] initWithRootViewController:searchVC];
//    MyViewController *myVC = [[MyViewController alloc] init];
//    UINavigationController *myNav = [[UINavigationController alloc] initWithRootViewController:myVC];
//    UITabBarController *tabBar = [[UITabBarController alloc] init];
//    tabBar.viewControllers = @[homeNav,searchNav,myNav];
//    tabBar.tabBar.tintColor = [UIColor whiteColor];
//    [self.navigationController pushViewController:tabBar animated:YES];
//}
@end

