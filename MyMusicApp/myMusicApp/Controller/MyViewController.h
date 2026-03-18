//
//  MyViewController.h
//  myMusicApp
//
//  Created by mac on 2025/12/10.
//

#import <UIKit/UIKit.h>

@interface MyViewController : UIViewController

@property (nonatomic, strong) NSMutableArray *favoriteMusicList;
@property (nonatomic, strong) NSMutableArray *historyMusicList;
@property (nonatomic, strong) NSMutableArray *localMusicList;
@property (nonatomic, strong) NSMutableArray *myPlaylist;

@end
