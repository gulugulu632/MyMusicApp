//
//  SceneDelegate.h
//  myMusicApp
//
//  Created by mac on 2025/12/10.
//

#import <UIKit/UIKit.h>
#import "PlayerViewController.h"

@interface SceneDelegate : UIResponder <UIWindowSceneDelegate>

@property (strong, nonatomic) UIWindow * window;
@property (nonatomic, strong) PlayerViewController *playerVC;

@end

