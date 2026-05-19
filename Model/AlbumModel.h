//
//  AlbumModel.h
//  myMusicApp
//
//  Created by mac on 2025/12/10.
//

#import <Foundation/Foundation.h>

@interface AlbumModel : NSObject

@property (nonatomic, copy) NSString *albumID;
@property (nonatomic, copy) NSString *albumName;
@property (nonatomic, copy) NSString *imageURL;
@property (nonatomic, assign) NSInteger totalTracks;
@property (nonatomic, copy) NSDate *releaseDate;
@property (nonatomic, copy) NSString *artistName;

@property (nonatomic, strong) NSArray *playableTrackIDs;

@end
