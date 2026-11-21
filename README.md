# 水排序游戏

使用 Flutter 和 Dart 开发的水排序益智游戏。点击源瓶，再点击空瓶或顶部同色且有剩余容量的瓶子，即可倒入能容纳的最大数量的连续同色水块。每个瓶子为空或装满同一种颜色时通关。

- 从 JSON 加载四个固定关卡。首次启动解锁第 1 关，通关和解锁记录保存在本地，首页可进入最后一个已解锁的关卡。
- 第 1 和第 2 关提供随选瓶和倒水状态变化的教程、瓶子完成标记，以及带视频演示的帮助页。
- 支持撤销、重置、BFS 单步提示和自动播放。
- 倒水动画根据瓶子位置选择从左侧或右侧靠近，使用两段水柱和液面动画。棋盘根据可用空间排列瓶子。

项目使用 Flutter Material 组件、`video_player` 和 `shared_preferences`。当前依赖锁定要求 Flutter 3.35.6 或更高版本，Dart SDK 约束为 `^3.9.2`。安装兼容的 Flutter SDK 和 Chrome 后，在仓库根目录启动 Web 版本。

```sh
flutter pub get
flutter run -d chrome
```

使用其他平台时，运行 `flutter devices` 查看设备，并将 `chrome` 换成目标设备 ID。教程视频的插件支持范围见[开发指南](docs/development.md#教程资源与视频平台)。

## 技术文档

- [项目架构](docs/architecture.md)
- [游戏流程](docs/game_flow.md)
- [BFS 求解](docs/bfs_algorithm.md)
- [倒水动画](docs/animation.md)
- [开发与 Dartdoc](docs/development.md)
