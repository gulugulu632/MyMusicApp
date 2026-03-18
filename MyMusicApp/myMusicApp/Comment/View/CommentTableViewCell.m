//
//  CommentTableViewCell.m
//  myMusicApp
//
//  Created by mac on 2026/3/4.
//

#import "CommentTableViewCell.h"
#import "CommentModel.h"
#import <Masonry/Masonry.h>
#import <SDWebImage/SDWebImage.h>

@interface CommentTableViewCell () <UITextViewDelegate>
@property (nonatomic, strong) UIImageView *avatarImageView;
@property (nonatomic, strong) UILabel *nameLabel;
@property (nonatomic, strong) UITextView *contentTextView;
@property (nonatomic, strong) UILabel *timeLabel;
@property (nonatomic, strong) UIButton *likeButton;
@property (nonatomic, strong) CommentModel *currentModel;
@end

@implementation CommentTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self setupUI];
        self.contentTextView.delegate = self;
    }
    return self;
}

- (void)setupUI {
    self.backgroundColor = [UIColor blackColor];
    self.selectionStyle = UITableViewCellSelectionStyleNone;
    
    self.avatarImageView = [[UIImageView alloc] init];
    self.avatarImageView.layer.cornerRadius = 18;
    self.avatarImageView.clipsToBounds = YES;
    self.avatarImageView.backgroundColor = [UIColor darkGrayColor];
    self.avatarImageView.contentMode = UIViewContentModeScaleAspectFill;
    [self.contentView addSubview:self.avatarImageView];
    
    self.nameLabel = [[UILabel alloc] init];
    self.nameLabel.textColor = [UIColor lightGrayColor];
    self.nameLabel.font = [UIFont systemFontOfSize:14];
    [self.contentView addSubview:self.nameLabel];
    
    self.contentTextView = [[UITextView alloc] init];
    self.contentTextView.editable = NO;
    self.contentTextView.selectable = YES;
    self.contentTextView.scrollEnabled = NO;
    self.contentTextView.backgroundColor = [UIColor clearColor];
    self.contentTextView.textColor = [UIColor whiteColor];
    self.contentTextView.font = [UIFont systemFontOfSize:15];
    self.contentTextView.dataDetectorTypes = UIDataDetectorTypeNone;
    self.contentTextView.linkTextAttributes = @{NSForegroundColorAttributeName: [UIColor systemBlueColor]};
    [self.contentView addSubview:self.contentTextView];
    
    self.timeLabel = [[UILabel alloc] init];
    self.timeLabel.textColor = [UIColor grayColor];
    self.timeLabel.font = [UIFont systemFontOfSize:12];
    [self.contentView addSubview:self.timeLabel];
    
    self.likeButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.likeButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.likeButton.titleLabel.font = [UIFont systemFontOfSize:12];
    [self.likeButton setImage:[UIImage imageNamed:@"UnLike"] forState:UIControlStateNormal];
    [self.likeButton setImage:[UIImage imageNamed:@"Like"] forState:UIControlStateSelected];
    [self.likeButton addTarget:self action:@selector(likeButtonTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.contentView addSubview:self.likeButton];
    
    [self setupConstraints];
}

- (void)setupConstraints {
    [self.avatarImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.equalTo(self.contentView).offset(10);
        make.size.mas_equalTo(CGSizeMake(36, 36));
    }];
    
    [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.avatarImageView.mas_right).offset(10);
        make.top.equalTo(self.avatarImageView);
        make.right.lessThanOrEqualTo(self.likeButton.mas_left).offset(-10);
    }];
    
    [self.contentTextView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nameLabel);
        make.top.equalTo(self.nameLabel.mas_bottom).offset(5);
        make.right.equalTo(self.contentView).offset(-10);
    }];
    
    [self.timeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nameLabel);
        make.top.equalTo(self.contentTextView.mas_bottom).offset(8);
        make.bottom.equalTo(self.contentView).offset(-10);
    }];
    
    [self.likeButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.contentView).offset(-10);
        make.centerY.equalTo(self.timeLabel);
        make.height.mas_equalTo(20);
    }];
}

- (void)configureWithModel:(CommentModel *)model {
    self.currentModel = model;
        [self configureAvatarWithModel:model];
    
    if (model.userName.length > 0) {
        self.nameLabel.text = model.userName;
    } else {
        self.nameLabel.text = @"匿名用户";
    }
    
    self.timeLabel.text = [self formatTime:model.time];
    
    [self.likeButton setTitle:[NSString stringWithFormat:@" %ld", (long)model.likedCount] forState:UIControlStateNormal];
    self.likeButton.selected = model.liked;
    
    [self configureContentTextViewWithModel:model];
}

- (void)configureAvatarWithModel:(CommentModel *)model {
    if (model.avatarUrl.length > 0) {
        NSURL *url = [NSURL URLWithString:model.avatarUrl];
        if (url) {
            [self.avatarImageView sd_setImageWithURL:url
                                     placeholderImage:[UIImage imageNamed:@"default_avatar"]
                                            completed:^(UIImage *image, NSError *error, SDImageCacheType cacheType, NSURL *imageURL) {
                if (error) {
                    NSLog(@"头像加载失败: %@", error.localizedDescription);
                    self.avatarImageView.image = [UIImage imageNamed:@"default_avatar"];
                }
            }];
        } else {
            self.avatarImageView.image = [UIImage imageNamed:@"default_avatar"];
        }
    } else {
        self.avatarImageView.image = [UIImage imageNamed:@"default_avatar"];
    }
}

- (void)configureContentTextViewWithModel:(CommentModel *)model {
    NSString *suffixStr = @"";
    NSString *displayContent = model.content;
    
    if (model.contentHeight > model.maxHeight) {
        if (model.isOpen) {
            suffixStr = @" 收起";
            displayContent = [model.content stringByAppendingString:suffixStr];
        } else {
            suffixStr = @"...展开";
            if (model.content.length > 40) {
                displayContent = [[model.content substringToIndex:40] stringByAppendingString:suffixStr];
            } else {
                displayContent = [model.content stringByAppendingString:suffixStr];
            }
        }
    }
    
    NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithString:displayContent
                                                                                          attributes:@{
                                                                                              NSFontAttributeName: [UIFont systemFontOfSize:15],
                                                                                              NSForegroundColorAttributeName: [UIColor whiteColor]
                                                                                          }];
    
    if (suffixStr.length > 0) {
        NSRange range = [displayContent rangeOfString:suffixStr];
        if (range.location != NSNotFound) {
            NSString *link = [[NSString stringWithFormat:@"openclose://%@", suffixStr]
                              stringByAddingPercentEncodingWithAllowedCharacters:
                              [NSCharacterSet URLQueryAllowedCharacterSet]];
            [attributedString addAttribute:NSLinkAttributeName
                                     value:link
                                     range:range];
            [attributedString addAttribute:NSForegroundColorAttributeName
                                     value:[UIColor systemBlueColor]
                                     range:range];
        }
    }
    
    self.contentTextView.attributedText = attributedString;
}

- (BOOL)textView:(UITextView *)textView shouldInteractWithURL:(NSURL *)URL inRange:(NSRange)characterRange interaction:(UITextItemInteraction)interaction {
    if ([URL.scheme isEqualToString:@"openclose"]) {
        if (self.openCloseBlock) {
            self.openCloseBlock();
        }
        return NO;
    }
    return YES;
}

- (void)likeButtonTapped {
    if (self.likeButtonTappedBlock) {
        self.likeButtonTappedBlock();
    }
}

- (NSString *)formatTime:(NSInteger)timestamp {
    NSDate *date = [NSDate dateWithTimeIntervalSince1970:timestamp / 1000];
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.dateFormat = @"yyyy-MM-dd HH:mm";
    return [formatter stringFromDate:date];
}

@end
