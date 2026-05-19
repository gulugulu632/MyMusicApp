//
//  MyManager.h
//  myMusicApp
//
//  Created by mac on 2026/2/19.
//

#import <Foundation/Foundation.h>
#import "TrackModel.h"

@interface MyManager : NSObject

+ (instancetype)sharedManager;
- (void)getAccountInfoWithCompletion:(void(^)(NSDictionary *account, NSError *error))compleion;
- (void)getSubCountWithCompletion:(void(^)(NSDictionary *subCount, NSError *error))completion;
- (void)getUserLevelWithCompletion:(void(^)(NSDictionary *levelInfo, NSError *error))completion;


@end
