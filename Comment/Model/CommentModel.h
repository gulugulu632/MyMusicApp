//
//  CommentModel.h
//  myMusicApp
//
//  Created by mac on 2026/3/4.
//

#import <Foundation/Foundation.h>

@interface CommentModel : NSObject

@property (nonatomic, copy) NSString *commentId;
@property (nonatomic, copy) NSString *content;
@property (nonatomic, assign) NSInteger time;
@property (nonatomic, assign) NSInteger likedCount;
@property (nonatomic, assign) BOOL liked;
@property (nonatomic, copy) NSString *userName;
@property (nonatomic, copy) NSString *avatarUrl;
@property (nonatomic, assign) BOOL isOpen;
@property (nonatomic, assign) CGFloat contentHeight;
@property (nonatomic, assign) CGFloat maxHeight;

@end
