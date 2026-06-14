//
//  MusicBarView.h
//  myMusicApp
//
//  Created by mac on 2025/12/12.
//

#import <UIKit/UIKit.h>
#import "TrackModel.h"

@class MusicBarView;

typedef void(^MusicBarTapBlock)(void);
typedef void(^MusicBarPlayBlock)(void);

@interface MusicBarView : UIView

@property (nonatomic, strong) UIImageView *coverImageView;
@property (nonatomic, strong) UILabel *musicLabel;
@property (nonatomic, strong) UILabel *artistLabel;
@property (nonatomic, strong) UIButton *playBtn;

@property (nonatomic, copy) MusicBarTapBlock tapBlock;
@property (nonatomic, copy) MusicBarPlayBlock playBlock;

+ (instancetype)sharedInstance;
+ (void)jumpToPlayer;
- (void)updateWithTrack:(NSString *)trackName artist:(NSString *)artist imageURL:(NSString *)imageURL;
- (void)updatePlayBtn:(BOOL)isPlaying;

@end
