//
//  HeaderView.m
//  myMusicApp
//
//  Created by mac on 2025/12/10.
//

#import "HeaderView.h"

@implementation HeaderView

- (instancetype)initWithFrame:(CGRect)frame {
    
    if (self = [super initWithFrame:frame]) {
        self.backgroundColor = [UIColor blackColor];
        
        self.btnArr = [NSMutableArray array];
        NSArray *titles = @[@"全部", @"音乐", @"播客"];
        
        CGFloat width = 60;
        CGFloat height = frame.size.height;
        
        for (int i = 0; i < 3; i++) {
            UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
            btn.frame = CGRectMake(10 * i + i * width, 0, width, height);
            btn.tag = i;
            btn.tintColor = [UIColor blackColor];
            btn.layer.cornerRadius = 20;
            [btn setTitle:titles[i] forState:UIControlStateNormal];
            if (i == 0) {
                btn.backgroundColor = [UIColor greenColor];
            } else {
                btn.backgroundColor = [UIColor whiteColor];
            }
            [btn addTarget:self action:@selector(pressBtn:) forControlEvents:UIControlEventTouchUpInside];
            [self addSubview:btn];
            [self.btnArr addObject:btn];
        }
    }
    return self;
}

- (void)pressBtn:(UIButton*)sender {
    for (UIButton *btn in self.btnArr) {
        if (btn == sender) {
            btn.backgroundColor = [UIColor greenColor];
        } else {
            btn.backgroundColor = [UIColor whiteColor];
        }
    }
}

@end
