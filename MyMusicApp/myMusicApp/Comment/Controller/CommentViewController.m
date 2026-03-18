//
//  CommentViewController.m
//  myMusicApp
//
//  Created by mac on 2026/3/4.
//

#import "CommentViewController.h"
#import "CommentModel.h"
#import "CommentTableViewCell.h"
#import "CommentManager.h"
#import "TrackModel.h"
#import "CommentHeaderView.h"
#import <Masonry/Masonry.h>

@interface CommentViewController () <UITableViewDelegate, UITableViewDataSource>

@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) NSMutableArray<CommentModel *> *commentList;
@property (nonatomic, assign) NSInteger musicId;
@property (nonatomic, assign) NSInteger currentOffset;
@property (nonatomic, assign) BOOL isLoading;
@property (nonatomic, strong) CommentHeaderView *headerView;

@end

@implementation CommentViewController

- (instancetype)initWithMusicId:(NSInteger)musicId {
    self = [super init];
    if (self) {
        self.musicId = musicId;
        self.commentList = [NSMutableArray array];
        self.currentOffset = 0;
        self.isLoading = NO;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.view.backgroundColor = [UIColor blackColor];
    self.navigationController.navigationBarHidden = YES;
    
    [self setupHeaderView];
    [self setupTableView];
    [self fetchComments];
}

- (void)setupHeaderView {
    self.headerView = [[CommentHeaderView alloc] init];
    [self.view addSubview:self.headerView];
    
    [self.headerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop);
        make.left.right.equalTo(self.view);
        make.height.mas_equalTo(50);
    }];
    
    __weak typeof(self) weakSelf = self;
    self.headerView.pressBackBlock = ^{
        [weakSelf.navigationController popViewControllerAnimated:YES];
    };
}

- (void)setupTableView {
    self.tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    self.tableView.backgroundColor = [UIColor blackColor];
    self.tableView.separatorColor = [UIColor darkGrayColor];
    self.tableView.estimatedRowHeight = 100;
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.tableFooterView = [[UIView alloc] init];
    
    [self.tableView registerClass:[CommentTableViewCell class] forCellReuseIdentifier:@"CommentCell"];
    [self.view addSubview:self.tableView];
    
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.headerView.mas_bottom);
        make.left.right.bottom.equalTo(self.view);
    }];
}

- (void)fetchComments {
    if (self.isLoading) {
        return;
    }
    self.isLoading = YES;
    
    TrackModel *track = [[TrackModel alloc] init];
    track.trackID = [NSString stringWithFormat:@"%ld", (long)self.musicId];
    
    [[CommentManager sharedManager] fetchCommentsWithTrack:track offset:self.currentOffset limit:20 completion:^(NSArray<CommentModel *> *comments, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            self.isLoading = NO;
            
            if (error || comments.count == 0) {
                return;
            }
            
            [self calculateTextHeightsForComments:comments];
            
            if (self.currentOffset == 0) {
                self.commentList = [comments mutableCopy];
            } else {
                [self.commentList addObjectsFromArray:comments];
            }
            
            [self.tableView reloadData];
            self.currentOffset += comments.count;
        });
    }];
}

- (void)calculateTextHeightsForComments:(NSArray<CommentModel *> *)comments {
    UIFont *font = [UIFont systemFontOfSize:15];
    CGFloat width = self.view.frame.size.width - 66;
    
    NSString *sampleText = @"这是一行用来计算高度的文本";
    CGFloat lineHeight = [sampleText boundingRectWithSize:CGSizeMake(width, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName: font} context:nil].size.height;
    
    for (CommentModel *model in comments) {
        model.maxHeight = lineHeight * 3;
        model.contentHeight = [model.content boundingRectWithSize:CGSizeMake(width, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName: font} context:nil].size.height;
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.commentList.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView
         cellForRowAtIndexPath:(NSIndexPath *)indexPath {

    CommentTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"CommentCell" forIndexPath:indexPath];

    __weak typeof(self) weakSelf = self;
    
    cell.likeButtonTappedBlock = ^{
        NSIndexPath *currentIndexPath = [weakSelf.tableView indexPathForCell:cell];
        if (!currentIndexPath) {
            return;
        }
        CommentModel *currentModel = weakSelf.commentList[currentIndexPath.row];
        if (currentModel.liked == YES) {
            currentModel.liked = NO;
            currentModel.likedCount = currentModel.likedCount - 1;
        } else {
            currentModel.liked = YES;
            currentModel.likedCount = currentModel.likedCount + 1;
        }

        [weakSelf.tableView reloadRowsAtIndexPaths:@[currentIndexPath]
                                  withRowAnimation:UITableViewRowAnimationNone];
    };

    cell.openCloseBlock = ^{
        NSIndexPath *currentIndexPath = [weakSelf.tableView indexPathForCell:cell];
        if (!currentIndexPath) {
            return;
        }

        CommentModel *currentModel = weakSelf.commentList[currentIndexPath.row];
        if (currentModel.isOpen == YES) {
            currentModel.isOpen = NO;
        } else {
            currentModel.isOpen = YES;
        }

        [weakSelf.tableView reloadRowsAtIndexPaths:@[currentIndexPath]
                                  withRowAnimation:UITableViewRowAnimationNone];
    };

    CommentModel *model = self.commentList[indexPath.row];
    [cell configureWithModel:model];

    return cell;
}
- (void)scrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate {
    CGFloat offsetY = scrollView.contentOffset.y;
    CGFloat contentHeight = scrollView.contentSize.height;
    CGFloat height = scrollView.frame.size.height;
    
    if (offsetY > contentHeight - height + 50 && !self.isLoading) {
        [self fetchComments];
    }
}

@end
