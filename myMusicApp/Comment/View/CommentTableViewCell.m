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
    self.likeButton.imageView.contentMode = UIViewContentModeScaleAspectFit;
    [self.likeButton setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [self.likeButton setImage:[UIImage imageNamed:@"UnLike"] forState:UIControlStateNormal];
    [self.likeButton setImage:[UIImage imageNamed:@"Like"] forState:UIControlStateSelected];
    if (@available(iOS 15.0, *)) {
        UIButtonConfiguration *configuration = [UIButtonConfiguration plainButtonConfiguration];
        configuration.contentInsets = NSDirectionalEdgeInsetsMake(2, 4, 2, 4);
        configuration.imagePadding = 4;
        self.likeButton.configuration = configuration;
    }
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
        make.height.mas_equalTo(28);
        make.width.greaterThanOrEqualTo(@60);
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
    
    // 实际高度>最大高度，需要添加后缀
    if (model.contentHeight > model.maxHeight) {
        // 文本展开时是“收起”的按钮
        if (model.isOpen) {
            suffixStr = @" 收起";
            // 内容拼接后缀
            displayContent = [model.content stringByAppendingString:suffixStr];
        } else {
            // 文本收起时是“展开“按钮
            suffixStr = @"...展开";
            // 内容过长时，只截取前40个字符，避免显示太乱
            if (model.content.length > 40) {
                displayContent = [[model.content substringToIndex:40] stringByAppendingString:suffixStr];
            } else {
                // 内容不长，直接拼接后缀
                displayContent = [model.content stringByAppendingString:suffixStr];
            }
        }
    }
    
    // 创建富文本并设置字体大小、颜色
    NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithString:displayContent attributes:@{NSFontAttributeName: [UIFont systemFontOfSize:15], NSForegroundColorAttributeName: [UIColor whiteColor]}];
    
    // 给富文本的后缀添加点击事件
    if (suffixStr.length > 0) {
        // 找到后缀在文本中的位置
        NSRange range = [displayContent rangeOfString:suffixStr];
        if (range.location != NSNotFound) {
            // 自定义协议头，用于识别点击事件
            NSString *link = [[NSString stringWithFormat:@"openclose://%@", suffixStr] stringByAddingPercentEncodingWithAllowedCharacters: [NSCharacterSet URLQueryAllowedCharacterSet]];
            // 给后缀添加点击链接
            [attributedString addAttribute:NSLinkAttributeName value:link range:range];
            // 设置后缀文字颜色
            [attributedString addAttribute:NSForegroundColorAttributeName value:[UIColor systemBlueColor] range:range];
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
