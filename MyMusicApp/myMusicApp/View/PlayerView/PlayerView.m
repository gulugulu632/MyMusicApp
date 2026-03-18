//
//  PlayerView.m
//  myMusicApp
//
//  Created by mac on 2025/12/15.
//

#import "PlayerView.h"
#import <Masonry/Masonry.h>

@implementation PlayerView

-(instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        self.backgroundColor = [UIColor blackColor];
        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    self.coverImageView = [[UIImageView alloc] init];
    self.coverImageView.backgroundColor = [UIColor darkGrayColor];
    self.coverImageView.layer.cornerRadius = 8;
    self.coverImageView.layer.masksToBounds = YES;
    [self addSubview:self.coverImageView];
    
    self.trackLabel = [[UILabel alloc] init];
    self.trackLabel.textColor = [UIColor whiteColor];
    self.trackLabel.font = [UIFont boldSystemFontOfSize:20];
    self.trackLabel.textAlignment = NSTextAlignmentCenter;
    [self addSubview:self.trackLabel];
    
    self.artistLabel = [[UILabel alloc] init];
    self.artistLabel.textColor = [UIColor lightGrayColor];
    self.artistLabel.font = [UIFont systemFontOfSize:14];
    self.artistLabel.textAlignment = NSTextAlignmentCenter;
    [self addSubview:self.artistLabel];
    
    self.slider = [[UISlider alloc] init];
    self.slider.minimumValue = 0;
    self.slider.maximumValue = 1;
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(pressSlider:)];
    [self.slider addGestureRecognizer:tap];
    [self addSubview:self.slider];
    
    self.currentTimeLabel = [[UILabel alloc] init];
    self.currentTimeLabel.text = @"00:00";
    self.currentTimeLabel.textColor = [UIColor lightGrayColor];
    self.currentTimeLabel.font = [UIFont systemFontOfSize:12];
    [self addSubview:self.currentTimeLabel];
    
    self.totalTimeLabel = [[UILabel alloc] init];
    self.totalTimeLabel.text = @"00:00";
    self.totalTimeLabel.textColor = [UIColor lightGrayColor];
    self.totalTimeLabel.font = [UIFont systemFontOfSize:12];
    self.totalTimeLabel.textAlignment = NSTextAlignmentRight;
    [self addSubview:self.totalTimeLabel];
    
    self.playBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.playBtn setImage:[[UIImage imageNamed:@"Play.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
    [self.playBtn setImage:[[UIImage imageNamed:@"Pause.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateSelected];
    [self addSubview:self.playBtn];
    
    self.preBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.preBtn setImage:[UIImage imageNamed:@"Prev.png"] forState:UIControlStateNormal];
    [self addSubview:self.preBtn];
    
    self.nextBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.nextBtn setImage:[UIImage imageNamed:@"Next.png"] forState:UIControlStateNormal];
    [self addSubview:self.nextBtn];
    
    self.backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.backBtn setImage:[UIImage imageNamed:@"Back.png"] forState:UIControlStateNormal];
    [self addSubview:self.backBtn];
    
    self.likeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.likeBtn setImage:[UIImage imageNamed:@"UnLike"] forState:UIControlStateNormal];
    [self.likeBtn setImage:[UIImage imageNamed:@"Like"] forState:UIControlStateSelected];
    [self.likeBtn addTarget:self action:@selector(likeButtonTapped) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:self.likeBtn];
    
    self.commentBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.commentBtn setImage:[UIImage imageNamed:@"Comment.png"] forState:UIControlStateNormal];
    [self.commentBtn addTarget:self action:@selector(commentButtonTapped) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:self.commentBtn];
    
    self.downLoadBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.downLoadBtn setImage:[UIImage imageNamed:@"Download.png"] forState:UIControlStateNormal];
    [self.downLoadBtn addTarget:self action:@selector(pressDownLoad) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:self.downLoadBtn];
    
    [self.slider addTarget:self action:@selector(dragBegin) forControlEvents:UIControlEventTouchDown];
    [self.slider addTarget:self action:@selector(dragEnd) forControlEvents:UIControlEventTouchUpInside | UIControlEventTouchUpOutside | UIControlEventTouchCancel];
    [self.slider addTarget:self action:@selector(sliderValueChanged:) forControlEvents:UIControlEventValueChanged];

    [self.trackLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.mas_top).offset(60);
        make.centerX.equalTo(self);
        make.left.right.equalTo(self).inset(40);
    }];
    [self.artistLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.trackLabel.mas_bottom).offset(10);
        make.centerX.equalTo(self);
        make.left.right.equalTo(self).inset(40);
    }];
    [self.coverImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self);
        make.centerY.equalTo(self).offset(-100);
        make.width.height.mas_equalTo(300);
    }];
    
    [self.playBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.mas_bottom).offset(-100);
        make.centerX.equalTo(self);
        make.width.height.mas_equalTo(60);
    }];
    [self.playBtn addTarget:self action:@selector(pressPlay) forControlEvents:UIControlEventTouchUpInside];
    
    [self.preBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.playBtn.mas_centerY);
        make.right.equalTo(self.playBtn.mas_left).offset(-40);
        make.width.height.mas_equalTo(40);
    }];
    [self.preBtn addTarget:self action:@selector(pressPrev) forControlEvents:UIControlEventTouchUpInside];
    
    [self.nextBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.playBtn.mas_centerY);
        make.left.equalTo(self.playBtn.mas_right).offset(40);
        make.width.height.mas_equalTo(40);
    }];
    [self.nextBtn addTarget:self action:@selector(pressNext) forControlEvents:UIControlEventTouchUpInside];
    
    [self.backBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self).offset(10);
        make.top.equalTo(self).offset(55);
        make.width.height.mas_equalTo(40);
    }];
    [self.backBtn addTarget:self action:@selector(pressBack) forControlEvents:UIControlEventTouchUpInside];
    
    [self.likeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nextBtn.mas_right).offset(20);
        make.centerY.equalTo(self.playBtn);
        make.width.height.mas_equalTo(40);
    }];
    
    [self.commentBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.slider.mas_top).offset(-20);
        make.right.equalTo(self).offset(-20);
        make.width.height.mas_equalTo(40);
    }];
    
    [self.downLoadBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.playBtn.mas_centerY);
        make.right.equalTo(self.preBtn.mas_left).offset(-30);
        make.width.height.mas_equalTo(40);
    }];
    
    [self.slider mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.playBtn.mas_top).offset(-60);
        make.left.right.equalTo(self).inset(10);
    }];
    
    [self.currentTimeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.slider.mas_bottom).offset(5);
        make.left.equalTo(self.slider.mas_left);
    }];
    
    [self.totalTimeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.slider.mas_bottom).offset(5);
        make.right.equalTo(self.slider.mas_right);
    }];
}

- (void)pressPlay {
    if ([self.delegate respondsToSelector:@selector(playerViewDidTapPlay:)]) {
        [self.delegate playerViewDidTapPlay:self];
    }
}

- (void)pressPrev {
    if ([self.delegate respondsToSelector:@selector(playerViewDidTapPrev:)]) {
        [self.delegate playerViewDidTapPrev:self];
    }
}

- (void)pressNext {
    if ([self.delegate respondsToSelector:@selector(playerViewDidTapNext:)]) {
        [self.delegate playerViewDidTapNext:self];
    }
}

- (void)pressBack {
    if ([self.delegate respondsToSelector:@selector(playerViewDidTapBack:)]) {
        [self.delegate playerViewDidTapBack:self];
    }
}

- (void)likeButtonTapped {
    self.likeBtn.selected = !self.likeBtn.selected;
    if ([self.delegate respondsToSelector:@selector(playerViewDidTapLike:)]) {
        [self.delegate playerViewDidTapLike:self];
    }
}

- (void)pressDownLoad {
    if ([self.delegate respondsToSelector:@selector(playerViewDidTapDownload:)]) {
        [self.delegate playerViewDidTapDownload:self];
    }
}

- (void)commentButtonTapped {
    if ([self.delegate respondsToSelector:@selector(playerViewDidTapComment:)]) {
        [self.delegate playerViewDidTapComment:self];
    }
}

- (void)dragBegin {
    [self.delegate playerViewDidBeginDrag];
}

- (void)dragEnd {
    [self.delegate playerViewDidEndDrag:self.slider.value];
}

- (void)sliderValueChanged:(UISlider *)slider {
    if ([self.delegate respondsToSelector:@selector(playerView:didSlideTo:)]) {
        [self.delegate playerView:self didSlideTo:slider.value];
    }
}

- (void)pressSlider:(UITapGestureRecognizer *)tap {
    CGPoint point = [tap locationInView:self.slider];
    CGFloat progress = point.x / self.slider.bounds.size.width;
    self.slider.value = progress;
    if ([self.delegate respondsToSelector:@selector(playerView:didSlideTo:)]) {
        [self.delegate playerView:self didSlideTo:progress];
    }
}

@end
