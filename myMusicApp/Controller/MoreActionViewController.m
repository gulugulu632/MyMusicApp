//
//  MoreActionViewController.m
//  myMusicApp
//
//  Created by mac on 2025/12/15.
//

#import "MoreActionViewController.h"

@interface MoreActionViewController ()

@property (nonatomic, strong) UITableView *tableView;

@end

@implementation MoreActionViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.tableView = [[UITableView alloc] initWithFrame:self.view.bounds];;
    self.tableView.backgroundColor = [UIColor greenColor];
    [self.view addSubview:self.tableView];
}

@end
