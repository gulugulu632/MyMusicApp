//
//  CommentHeaderView.h
//  myMusicApp
//
//  Created by mac on 2026/3/5.
//

#import <UIKit/UIKit.h>

typedef void(^BackBlock)(void);

@interface CommentHeaderView : UIView

@property (nonatomic, strong) UIButton *backBtn;

@property (nonatomic, copy) BackBlock pressBackBlock;

@end
