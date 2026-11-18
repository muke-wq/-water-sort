# 开发与 Dartdoc

当前 `pubspec.lock` 要求 Flutter SDK 至少为 3.35.0，`pubspec.yaml` 将 Dart SDK 约束为 `^3.9.2`。安装符合这两个条件的 Flutter SDK，并配置目标平台的开发环境。以下命令在仓库根目录运行。

```sh
flutter doctor
flutter pub get
flutter devices
flutter run -d <device-id>
flutter analyze
```

将 `<device-id>` 替换为 `flutter devices` 列出的标识。静态分析使用 `analysis_options.yaml` 中配置的 Flutter lints。

## 教程资源与视频平台

- `assets/images/tutorial/finished.png` 和 `assets/images/tutorial/unfinished.png` 用于瓶子完成标记。同目录的 `tip.png` 已随资源打包。
- `assets/videos/tutorial.mp4` 由帮助页的 `TutorialVideo` 通过 `VideoPlayerController.asset` 加载。
- `assets/images/game/background.png` 已随资源打包。当前对局页使用代码指定的棋盘背景色。

`pubspec.yaml` 注册了上述三个资源目录。当前依赖中的 `video_player` 提供 Android、iOS、macOS 和 Web 实现。使用 Chrome 检查教程视频时，进入第 1 关并点击教程旁的问号。

## 生成 API 文档

使用同一套 Flutter SDK 提供的 Dart 命令，从项目根目录执行：

```sh
dart doc
```

打开 `doc/api/index.html`，通过库索引或搜索查看 `Bottle`、`GameController`、`BfsResult` 和 `WaterGeometryCalculator` 等公开 API。生成目录 `doc/api/` 已由 Git 忽略。本文档所在的 `docs/` 保存手写技术文档。

维护 API 说明时使用 `///`，用 `[Identifier]` 引用当前作用域中可解析的 Dart 标识符。页面私有方法的协作流程见[对局流程](game_flow.md)和[动画说明](animation.md)。

## 调试

对局页通过 `GameDebugConfig()` 使用默认设置，各开关均关闭。调试时可设置 `solver: true`，在控制台查看 BFS 搜索统计。`game`、`animation`、`water` 和 `async` 控制相关日志，`visual` 控制棋盘上的连接点与液面标记。
