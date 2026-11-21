# 开发与 Dartdoc

当前 `pubspec.lock` 要求 Flutter SDK 至少为 3.35.6，`pubspec.yaml` 将 Dart SDK 约束为 `^3.9.2`。安装符合这两个条件的 Flutter SDK，并配置目标平台的开发环境。以下命令在仓库根目录运行。

```sh
flutter doctor
flutter pub get
flutter devices
flutter run -d <device-id>
flutter analyze
```

将 `<device-id>` 替换为 `flutter devices` 列出的标识。静态分析使用 `analysis_options.yaml` 中配置的 Flutter lints。

## 关卡资源与本地存档

`assets/data/levels.json` 是关卡数组。每个对象包含整数 `id` 和瓶组 `bottles`。关卡 ID 按资源顺序从 1 连续编号，供 `getNextLevel()` 和 `completeLevel()` 按索引访问。每个瓶子是按瓶底到瓶顶排列的颜色数组，容量为四格，`[]` 表示空瓶。资源读取接受 `r`、`b`、`g`、`y`、`p`，分别表示红、蓝、绿、黄、紫色。

`LevelManager.initialize()` 先载入资源，再从 `SharedPreferences` 的 `game_progress` 键恢复 `unlockedLevelIds` 和 `completedLevelIds`。首次运行时创建首关进度，读取已有存档时按 ID 匹配当前资源中的关卡。通关保存由 `saveProgress()` 执行，捕获到的存档异常会记录到日志。

`saveLevels()` 将关卡定义导出到单独的 `levels` 键，启动仍从打包资源加载关卡。导出使用 `Bottle.toJson()`，其中颜色采用完整枚举名，例如 `"yellow"`。当前 `Bottle.fromJson()` 只接受单字符编码，因此把导出数据用作资源前需要转换颜色编码。关卡定义的序列化字段是 `id` 和 `bottles`，进度通过独立的 `game_progress` 保存。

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

对局页通过 `GameDebugConfig()` 使用默认设置，各开关均关闭。调试时可设置 `solver: true`，在控制台查看 BFS 搜索统计。`game`、`animation`、`water` 和 `async` 控制相关日志，`visual` 控制瓶口、连接点、液面与侧边留白标记。

在支持 Flutter DevTools Performance 的设备上，可用 `flutter run --profile -d <device-id>` 采集帧耗时。`BoardLayout.create` 和 `BoardLayout.placements` 分别标记布局对象创建和瓶子坐标生成。坐标生成会在首次访问时触发延迟初始化的排列评分。 `debugAnimationStage()` 接收非零毫秒值时才创建 `AnimationStage` 时间线任务，当前动画调用均传入 0。
