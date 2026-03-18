//
//  PlaylistTableViewCell.m
//  myMusicApp
//
//  Created by mac on 2025/12/15.
//

#import "PlaylistTableViewCell.h"
#import "PlaylistCollectionViewCell.h"
#import <Masonry/Masonry.h>

@implementation PlaylistTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self setupCollectionView];
        self.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    return self;
}

- (void)setupCollectionView {
    self.sectionLabel = [[UILabel alloc] init];
    self.sectionLabel.font = [UIFont boldSystemFontOfSize:30];
    self.sectionLabel.textColor = [UIColor whiteColor];
    [self.contentView addSubview:self.sectionLabel];
    
    [self.sectionLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.equalTo(self.contentView).offset(10);
        make.height.mas_equalTo(30);
        make.width.mas_equalTo(300);
    }];
    
    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
    layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
    layout.minimumLineSpacing = 20;
    layout.itemSize = CGSizeMake(90, 130);
    layout.sectionInset = UIEdgeInsetsMake(0, 0, 0, 0);
    
    self.collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
    self.collectionView.delegate = self;
    self.collectionView.dataSource = self;
    [self.collectionView registerClass:[PlaylistCollectionViewCell class] forCellWithReuseIdentifier:@"playlistCell"];
    self.collectionView.backgroundColor = [UIColor blackColor];
    [self.contentView addSubview:self.collectionView];
    
    [self.collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.sectionLabel.mas_bottom).offset(10);
        make.bottom.equalTo(self.contentView.mas_bottom).offset(-10);
        make.left.equalTo(self.contentView.mas_left).offset(10);
        make.right.equalTo(self.contentView.mas_right).offset(-10);
    }];
}

- (void)configureWithPlaylists:(NSArray<PlaylistModel*> *)playlists {
    self.playlists = playlists;
    [self.collectionView reloadData];
}

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    NSLog(@"有几个：%lu", (unsigned long)self.playlists.count);
    return self.playlists.count;
}

- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    PlaylistCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"playlistCell" forIndexPath:indexPath];
    cell.backgroundColor = [UIColor blackColor];
    PlaylistModel *model = self.playlists[indexPath.item];
    [cell configureWithModel:model];
    
    __weak typeof(self) weakSelf = self;
    cell.tapCollectionViewBlock = ^(PlaylistModel *playlist) {
        if (weakSelf.tapTableViewBlock) {
            weakSelf.tapTableViewBlock(playlist);
        }
    };
    return cell;
}

@end
