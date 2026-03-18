//
//  CacheRecordModel+WCTTableCoding.h
//  myMusicApp
//
//  Created by mac on 2026/3/12.
//

#import "CacheRecordModel.h"
#import <WCDBObjc/WCDBObjc.h>

NS_ASSUME_NONNULL_BEGIN

@interface CacheRecordModel (WCTTableCoding) <WCTTableCoding>

WCDB_PROPERTY(trackID)
WCDB_PROPERTY(trackName)
WCDB_PROPERTY(artist)
WCDB_PROPERTY(imageURL)
WCDB_PROPERTY(localFilePath)
WCDB_PROPERTY(lastAccessTime)
WCDB_PROPERTY(accessCount)
WCDB_PROPERTY(cacheTime)

@end

NS_ASSUME_NONNULL_END
