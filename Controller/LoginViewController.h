//
//  LoginViewController.h
//  myMusicApp
//
//  Created by mac on 2026/2/21.
//

#import "ViewController.h"
#import "LoginView.h"
#import "LoginManager.h"
#import "UserModel.h"

@interface LoginViewController : ViewController

@property (nonatomic, strong) LoginView *loginView;
@property (nonatomic, strong) LoginManager *manager;

@property(nonatomic,strong) NSString *qrKey;
@property(nonatomic,strong) NSTimer *timer;

@end
