//
//  ArtistModel.h
//  myMusicApp
//
//  Created by mac on 2025/12/12.
//

#import <Foundation/Foundation.h>

@interface ArtistModel : NSObject

@property (nonatomic, copy) NSString* artistID;
@property (nonatomic, copy) NSString *artistName;
@property (nonatomic, copy) NSString *imageURL;
@property (nonatomic, assign) NSInteger albumSize;

@end
