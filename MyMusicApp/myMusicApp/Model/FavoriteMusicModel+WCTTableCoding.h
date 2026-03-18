//
//  FavoriteMusicModel+WCTTableCoding.h
//  myMusicApp
//
//  Created by mac on 2026/3/4.
//

#import "FavoriteMusicModel.h"
#import <WCDBObjc/WCDBObjc.h>

NS_ASSUME_NONNULL_BEGIN

@interface FavoriteMusicModel (WCTTableCoding) <WCTTableCoding>

WCDB_PROPERTY(trackID)
WCDB_PROPERTY(trackName)
WCDB_PROPERTY(artist)
WCDB_PROPERTY(imageURL)
WCDB_PROPERTY(playURL)
WCDB_PROPERTY(favoriteTime)

@end

NS_ASSUME_NONNULL_END
