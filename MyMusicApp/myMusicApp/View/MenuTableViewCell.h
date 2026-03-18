//
//  MenuTableViewCell.h
//  myMusicApp
//
//  Created by mac on 2026/3/4.
//

#import <UIKit/UIKit.h>

@interface MenuTableViewCell : UITableViewCell

@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *countLabel;

- (void)configureWithTitle:(NSString *)title count:(NSInteger)count;

@end
