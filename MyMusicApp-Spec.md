# MyMusicApp - 项目规格文档

## 1. 项目概述

一款 iOS 音乐流媒体播放应用，支持在线搜索、播放、缓存音乐，以及歌单管理、收藏、播放历史等功能。

- **语言:** Objective-C
- **最低版本:** iOS 12.0
- **架构模式:** MVC + Manager 单例服务层
- **构建系统:** Xcode + CocoaPods

---

## 2. 技术栈与第三方库

| 库 | 版本 | 用途 |
|---|---|---|
| AFNetworking | 4.0 | HTTP 网络请求 |
| YYModel | 1.0 | JSON ↔ Model 自动映射 |
| Masonry | 1.1 | Auto Layout 链式约束 |
| SDWebImage | 5.0 | 图片异步加载与缓存 |
| WCDB.objc | - | SQLite 数据库（微信出品） |
| LookinServer | Debug | UI 调试工具 |

**系统框架:**
- AVFoundation — 音频播放 (AVPlayer)
- UIKit — UI 构建

---

## 3. 架构设计

### 3.1 整体分层

```
┌─────────────────────────────────┐
│         View Layer              │
│  (UITableViewCell/CollectionView│
│   + 自定义 View)                 │
├─────────────────────────────────┤
│       Controller Layer          │
│  (ViewController, TabBar, Nav)  │
├─────────────────────────────────┤
│        Manager Layer            │
│  (单例服务: 网络/播放/缓存/搜索)  │
├─────────────────────────────────┤
│         Model Layer             │
│  (数据模型 + WCDB 持久化)         │
└─────────────────────────────────┘
```

### 3.2 导航结构

```
UITabBarController (root)
├── Home (UINavigationController)
│   └── HomeViewController — 推荐专辑/歌单/歌手
├── Search (UINavigationController)
│   └── SearchViewController — 搜索音乐
└── My (UINavigationController)
    └── MyViewController — 个人中心
        ├── FavoriteListViewController — 收藏列表
        ├── HistoryViewController — 播放历史
        ├── LocalMusicListViewController — 本地缓存音乐
        ├── MyPlaylistViewController — 我的歌单
        └── LoginViewController — 登录

全局浮层: MusicBarView (底部迷你播放条)
全屏页: PlayerViewController (播放详情页)
```

---

## 4. Manager 层详细设计

### 4.1 NetworkManager (网络层)
- 单例，封装 AFHTTPSessionManager
- 提供 `baseURLString`、`GET` 统一请求方法
- 所有 API 请求通过此类分发

### 4.2 PlayerManager (播放器)
- 单例，基于 AVPlayer
- 核心功能：`playTrack:`, `play`, `pause`, `prev`, `next`, `seekTo:`
- 时间观察回调 `addTimeObserver:` 用于 UI 进度条更新

### 4.3 MusiclistManager (播放列表)
- 单例，维护当前播放队列 `playlist` 和 `currentIndex`
- 提供 `prevTrack` / `nextTrack` 切换
- `playWithPlaylist:index:` 开始播放指定歌单

### 4.4 SearchManager (搜索)
- 单例，`searchMusicWithKeywords:limit:completion:`
- 支持取消当前搜索任务

### 4.5 PlaylistManager (歌单)
- 单例，歌单搜索、随机生成、详情获取
- `getTrackPlayURLWithID:` 获取播放地址

### 4.6 AlbumManager / ArtistManager (专辑/歌手)
- 单例，首页推荐数据获取

### 4.7 CacheManager (缓存管理)
- 单例，歌曲文件缓存管理
- 自动缓存播放过的歌曲
- 缓存清理策略

### 4.8 StreamingAudioCacheManager (流式缓存)
- 非单例，每个 track 实例化
- 边播边缓存：`prepareWithCompletion:` → `dataForOffset:length:completion:`
- 支持 Range 请求、分块加载

### 4.9 MusicResourceLoaderDelegate (AVAssetResourceLoader)
- 实现 AVAssetResourceLoaderDelegate 协议
- 拦截 AVPlayer 的资源加载请求
- 配合 StreamingAudioCacheManager 实现边播边缓存

### 4.10 PreloadManager (预加载)
- 单例，预加载下一首歌的音频数据

### 4.11 LikeManager (收藏)
- 单例，管理用户收藏的歌曲列表

### 4.12 LoginManager (登录)
- 单例，当前仅支持游客登录
- `isGuestLogin` / `isLogin` 状态

---

## 5. Model 层

| Model | 关键属性 | 持久化 |
|---|---|---|
| TrackModel | trackID, trackName, imageURL, playURL, artist, duration, isCollected, isCached | 无 |
| PlaylistModel | playlistID, playlistName, imageURL, description, trackList | 无 |
| AlbumModel | 专辑信息 | 无 |
| ArtistModel | 歌手信息 | 无 |
| UserModel | userId, userName, avatarUrl, phone | 无 |
| FavoriteMusicModel | 收藏歌曲 | WCDB |
| PlayHistoryModel | 播放历史 | WCDB |
| PlaylistFavoriteModel | 收藏歌单 | WCDB |
| DownloadMusicModel | 下载歌曲 | WCDB |
| CacheRecordModel | 缓存记录 | WCDB |
| ResultModel | 搜索结果 | 无 |
| CommentModel | 评论 | 无 |

---

## 6. View 层

### 6.1 HomeView
- HeaderView — 顶部轮播/标题
- AlbumCollectionViewCell / AlbumTableViewCell — 专辑展示
- PlaylistCollectionViewCell / PlaylistTableViewCell — 歌单展示
- ArtistCollectionViewCell / ArtistTableViewCell — 歌手展示

### 6.2 SearchView
- SearchBarView — 搜索栏
- RecommendCollectionViewCell — 推荐搜索
- ResultTableViewCell — 搜索结果行

### 6.3 PlayerView
- PlayerView — 播放器主视图（封面、控制按钮、进度条）
- HistoryTableViewCell / FavoriteTableViewCell / LocalMusicTableViewCell

### 6.4 PlaylistDetailView
- PlaylistDetailCollectionViewCell / PlaylistDetailTableViewCell

### 6.5 其他
- MusicBarView — 底部迷你播放条（全局浮层）
- LoginView — 登录界面
- PersonalView — 个人中心
- MenuTableViewCell — 菜单列表

---

## 7. 功能模块

### 7.1 首页推荐
- 专辑分组展示
- 歌单分组展示
- 歌手分组展示
- 点击进入详情页

### 7.2 搜索
- 关键词搜索音乐
- 搜索结果列表展示
- 支持取消搜索

### 7.3 音乐播放
- AVPlayer 播放在线音频
- 播放/暂停/上一首/下一首
- 进度条拖拽
- 底部迷你播放条 (MusicBarView)
- 全屏播放页 (PlayerViewController)

### 7.4 流式缓存
- 边播边缓存（StreamingAudioCacheManager）
- AVAssetResourceLoader 拦截实现
- 支持 Range 请求断点续传
- 预加载下一首

### 7.5 收藏
- 收藏/取消收藏歌曲
- 收藏列表展示
- WCDB 持久化

### 7.6 播放历史
- 自动记录播放历史
- 历史列表展示
- WCDB 持久化

### 7.7 本地缓存管理
- 查看已缓存歌曲列表
- 缓存清理

### 7.8 用户系统
- 游客登录
- 登录状态管理

### 7.9 评论系统
- CommentViewController / CommentManager / CommentModel
- 评论展示

---

## 8. 数据流示例

### 播放一首歌的完整流程:
```
用户点击歌曲
  → MusiclistManager.playWithPlaylist:index:
    → PlaylistManager.getTrackPlayURLWithID: (获取播放URL)
      → PlayerManager.playTrack:
        → StreamingAudioCacheManager 初始化
          → MusicResourceLoaderDelegate 拦截资源加载
            → 边播放边缓存到本地
              → CacheManager 记录缓存状态
```

---

## 9. 目录结构

```
MyMusicApp/
├── myMusicApp/
│   ├── AppDelegate.h/m
│   ├── SceneDelegate.h/m      — TabBar + MusicBarView 初始化
│   ├── Controller/
│   │   ├── HomeViewController       — 首页
│   │   ├── SearchViewController     — 搜索
│   │   ├── MyViewController         — 个人中心
│   │   ├── PlayerViewController     — 播放详情
│   │   ├── LoginViewController      — 登录
│   │   ├── PlaylistDetailViewController — 歌单详情
│   │   ├── FavoriteListViewController   — 收藏列表
│   │   ├── HistoryViewController        — 播放历史
│   │   ├── LocalMusicListViewController — 本地音乐
│   │   ├── MyPlaylistViewController     — 我的歌单
│   │   └── MoreActionViewController     — 更多操作
│   ├── Manager/
│   │   ├── NetworkManager           — 网络请求
│   │   ├── PlayerManager            — AVPlayer 播放器
│   │   ├── MusiclistManager         — 播放队列
│   │   ├── SearchManager            — 搜索
│   │   ├── PlaylistManager          — 歌单
│   │   ├── AlbumManager             — 专辑
│   │   ├── ArtistManager            — 歌手
│   │   ├── CacheManager             — 缓存管理
│   │   ├── StreamingAudioCacheManager — 流式缓存
│   │   ├── MusicResourceLoaderDelegate — 资源加载代理
│   │   ├── PreloadManager           — 预加载
│   │   ├── LikeManager              — 收藏
│   │   ├── LoginManager             — 登录
│   │   └── MyManager                — 个人中心
│   ├── Model/
│   │   ├── TrackModel               — 歌曲
│   │   ├── PlaylistModel            — 歌单
│   │   ├── AlbumModel               — 专辑
│   │   ├── ArtistModel              — 歌手
│   │   ├── UserModel                — 用户
│   │   ├── ResultModel              — 搜索结果
│   │   ├── FavoriteMusicModel       — 收藏 (WCDB)
│   │   ├── PlayHistoryModel         — 历史 (WCDB)
│   │   ├── PlaylistFavoriteModel    — 歌单收藏 (WCDB)
│   │   ├── DownloadMusicModel       — 下载 (WCDB)
│   │   └── CacheRecordModel         — 缓存记录 (WCDB)
│   ├── View/
│   │   ├── HomeView/                — 首页 Cell
│   │   ├── SearchView/              — 搜索 View
│   │   ├── PlayerView/              — 播放器 View
│   │   ├── PlaylistDetailView/      — 歌单详情 Cell
│   │   ├── BarView/                 — 底部迷你播放条
│   │   ├── LoginView.m              — 登录视图
│   │   ├── PersonalView.m           — 个人中心视图
│   │   └── MenuTableViewCell.m      — 菜单 Cell
│   ├── Comment/                     — 评论模块 (独立 MVC)
│   │   ├── Controller/
│   │   ├── Manager/
│   │   ├── Model/
│   │   └── View/
│   └── Photo/                       — 图片资源
├── Pods/                            — CocoaPods 依赖
├── Podfile
└── MyMusicApp-Spec.md               — 本文档
```

---

## 10. 编码规范

- **单例模式:** 所有 Manager 使用 `+ sharedManager` 或 `+ shared`
- **命名:** 驼峰命名，前缀遵循苹果规范（无自定义前缀）
- **Block 回调:** 网络请求和异步操作统一使用 completion block
- **布局:** 纯代码 + Masonry，无 Storyboard（除 LaunchScreen）
- **Model 映射:** YYModel 自动 JSON 转 Model
- **数据库:** WCDB 的 WCTTableCoding 协议 + Category 文件
- **图片加载:** SDWebImage 统一处理

---

## 11. 待优化 / 可扩展方向

1. **架构升级:** MVC → MVVM，引入数据绑定
2. **网络层抽象:** 增加 API 枚举/路由层，统一错误处理
3. **播放器增强:** 后台播放、锁屏控制、AirPlay
4. **用户系统:** 完整登录注册、Token 管理
5. **离线下载:** 完善 DownloadMusicModel 的下载功能
6. **单元测试:** 目前测试文件为空，需补充
7. **Swift 混编:** 新模块可考虑 Swift 编写
