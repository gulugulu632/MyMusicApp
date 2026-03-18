//
//  ResultModel.h
//  myMusicApp
//
//  Created by mac on 2026/1/21.
//

#import <Foundation/Foundation.h>
#import "PlaylistModel.h"
#import "TrackModel.h"

@interface ResultModel : NSObject

@property (nonatomic, strong) NSArray<TrackModel *> *tracks;

@end
