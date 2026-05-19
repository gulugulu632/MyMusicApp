//
//  UserModel.h
//  myMusicApp
//
//  Created by mac on 2026/2/20.
//

#import <Foundation/Foundation.h>

@interface UserModel : NSObject

@property(nonatomic,strong)NSString *userId;
@property(nonatomic,strong)NSString *userName;
@property(nonatomic,strong)NSString *avatarUrl;
@property(nonatomic,strong)NSString *phone;

@end
