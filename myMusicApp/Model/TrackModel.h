//
//  TrackModel.h
//  myMusicApp
//
//  Created by mac on 2025/12/11.
//

#import <Foundation/Foundation.h>

@interface TrackModel : NSObject

@property (nonatomic, copy) NSString *trackID;
@property (nonatomic, copy) NSString *trackName;
@property (nonatomic, copy) NSString *imageURL;
@property (nonatomic, copy) NSString *playURL;
@property (nonatomic, copy) NSString *artist;
@property (nonatomic, assign) NSTimeInterval duration;
@property (nonatomic, assign) BOOL isCollected;
@property (nonatomic, assign) BOOL isCached;

@end
