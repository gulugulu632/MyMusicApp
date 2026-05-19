//
//  MyPlaylistViewController.h
//  myMusicApp
//
//  Created by mac on 2026/3/16.
//

#import <UIKit/UIKit.h>
#import "PlaylistModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface MyPlaylistViewController : UIViewController

@property (nonatomic, strong) NSArray<PlaylistModel *> *playlists;

@end

NS_ASSUME_NONNULL_END

