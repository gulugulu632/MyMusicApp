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

//- (void)sendCode {
//    NSString *phone = self.loginView.phoneField.text;
//    [[LoginManager sharedManager] sendCaptcha:phone completion:^(BOOL success, NSString *msg) {
//        NSLog(@"%@", msg);
//    }];
//}
//
//- (void)login {
//    NSString *phone = self.loginView.phoneField.text;
//    NSString *captcha = self.loginView.captchaField.text;
//    [[LoginManager sharedManager] loginWithPhone:phone captcha:captcha completion:^(UserModel *user, NSString *msg) {
//        if (user) {
//            NSLog(@"登录成功: %@", user.userName);
//            [self enterMainPage];
//        } else {
//            NSLog(@"登录失败: %@", msg);
//        }
//    }];
//}
//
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

