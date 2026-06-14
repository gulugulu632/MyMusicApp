//
//  ArtistTableViewCell.h
//  myMusicApp
//
//  Created by mac on 2025/12/12.
//

#import <UIKit/UIKit.h>
#import "ArtistModel.h"

typedef void(^ArtistTapBlock)(ArtistModel *artist);

@interface ArtistTableViewCell : UITableViewCell<UICollectionViewDelegate, UICollectionViewDataSource>

@property (nonatomic, strong) UICollectionView *collectionView;
@property (nonatomic, strong) NSArray<ArtistModel*> *artists;
@property (nonatomic, strong) UILabel *sectionLabel;

@property (nonatomic, copy) ArtistTapBlock tapTableViewBlock;

- (void)configureWithArtists:(NSArray<ArtistModel*> *)artists;

@end
