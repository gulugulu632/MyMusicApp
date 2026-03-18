//
//  PlayHistoryModel+WCTTableCoding.h
//  myMusicApp
//
//  Created by mac on 2026/3/1.
//

#import "PlayHistoryModel.h"
#import <WCDBObjc/WCDBObjc.h>

NS_ASSUME_NONNULL_BEGIN

@interface PlayHistoryModel (WCTTableCoding) <WCTTableCoding>

WCDB_PROPERTY(trackID)
WCDB_PROPERTY(trackName)
WCDB_PROPERTY(artist)
WCDB_PROPERTY(imageURL)
WCDB_PROPERTY(playURL)
WCDB_PROPERTY(playTime)

@end

NS_ASSUME_NONNULL_END
