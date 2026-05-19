//
//  SearchBarView.m
//  myMusicApp
//
//  Created by mac on 2026/1/16.
//

#import "SearchBarView.h"

@implementation SearchBarView

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        self.backgroundColor = [UIColor blackColor];
        
        self.searchBar = [[UISearchBar alloc] initWithFrame:self.bounds];
        self.searchBar.placeholder = @"点击搜索";
        self.searchBar.tintColor = [UIColor whiteColor];
        self.searchBar.searchBarStyle = UISearchBarStyleMinimal;
        [self addSubview:self.searchBar];
    }
    return self;
}

@end
