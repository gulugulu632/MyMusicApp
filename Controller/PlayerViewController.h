//
//  PlayerViewController.h
//  myMusicApp
//
//  Created by mac on 2025/12/12.
//

#import "ViewController.h"
#import "PlayerView.h"
#import "TrackModel.h"
#import "PlayerManager.h"
#import "MusicBarView.h"

@interface PlayerViewController : ViewController

@property (nonatomic, strong) TrackModel *trackModel;
@property (nonatomic, strong) PlayerView *playerView;
@property (nonatomic, strong) PlayerManager *playerManager;
@property (nonatomic, strong) MusicBarView *musicBarView;
@property (nonatomic, assign) BOOL isDraggingSlider;
@property (nonatomic, assign) BOOL fromMusicBar;
@property (nonatomic, strong) UIButton *likeButton;
@property (nonatomic, strong, nullable) UIAlertController *loadingAlert;


@end
