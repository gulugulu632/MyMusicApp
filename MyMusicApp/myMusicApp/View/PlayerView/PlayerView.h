//
//  PlayerView.h
//  myMusicApp
//
//  Created by mac on 2025/12/15.
//

#import <UIKit/UIKit.h>

@class PlayerView;

@protocol PlayerViewDelegate <NSObject>

- (void)playerViewDidTapPlay:(PlayerView *)playerView;
- (void)playerViewDidTapPrev:(PlayerView *)playerView;
- (void)playerViewDidTapNext:(PlayerView *)playerView;
- (void)playerViewDidTapBack:(PlayerView *)playerView;
- (void)playerViewDidTapLike:(PlayerView *)playerView;
- (void)playerViewDidTapDownload:(PlayerView *)playerView;
- (void)playerViewDidTapComment:(PlayerView *)playerView;

- (void)playerViewDidBeginDrag;
- (void)playerViewDidEndDrag:(float)value;
- (void)playerView:(PlayerView *)playerView didSlideTo:(float)value;

@end

@interface PlayerView : UIView

@property (nonatomic, strong) UILabel *trackLabel;
@property (nonatomic, strong) UILabel *artistLabel;
@property (nonatomic, strong) UIImageView *coverImageView;
@property (nonatomic, strong) UISlider *slider;
@property (nonatomic, strong) UILabel *currentTimeLabel;
@property (nonatomic, strong) UILabel *totalTimeLabel;
@property (nonatomic, strong) UIButton *preBtn;
@property (nonatomic, strong) UIButton *playBtn;
@property (nonatomic, strong) UIButton *nextBtn;
@property (nonatomic, strong) UIButton *backBtn;
@property (nonatomic, strong) UIButton *likeBtn;
@property (nonatomic, strong) UIButton *downLoadBtn;
@property (nonatomic, strong) UIButton *commentBtn;

@property (nonatomic, weak) id<PlayerViewDelegate> delegate;

@end
