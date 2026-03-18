//
//  SearchManager.h
//  myMusicApp
//
//  Created by mac on 2026/1/22.
//

#import <Foundation/Foundation.h>
#import "TrackModel.h"

typedef void(^SearchCompletion)(NSArray<TrackModel *> *tracks, NSError *error);

@interface SearchManager : NSObject

@property (nonatomic, strong) NSURLSessionDataTask *currentTask;
- (void)cancelCurrentSearch;

+ (instancetype)sharedManager;
- (void)searchMusicWithKeywords:(NSString *)keywords limit:(NSInteger)limit completion:(SearchCompletion)completion;

@end
