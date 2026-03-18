//
//  PlaylistFavoriteModel+WCTTableCoding.h
//  myMusicApp
//
//  Created by mac on 2026/3/16.
//

#import "PlaylistFavoriteModel.h"
#import <WCDBObjc/WCDBObjc.h>

NS_ASSUME_NONNULL_BEGIN

@interface PlaylistFavoriteModel (WCTTableCoding) <WCTTableCoding>

WCDB_PROPERTY(playlistID)
WCDB_PROPERTY(playlistName)
WCDB_PROPERTY(imageURL)
WCDB_PROPERTY(playlistDescription)
WCDB_PROPERTY(favoriteTime)

@end

NS_ASSUME_NONNULL_END

