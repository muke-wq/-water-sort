# 开发与 Dartdoc

安装与 `pubspec.yaml` 中 Dart SDK 约束 `^3.9.2` 兼容的 Flutter SDK，并配置目标平台的开发环境。在仓库根目录运行：

```sh
flutter doctor
flutter pub get
flutter devices
flutter run -d <device-id>
flutter analyze
```

将 `<device-id>` 替换为 `flutter devices` 列出的标识。静态分析使用 `analysis_options.yaml` 中配置的 Flutter lints。

## 生成 API 文档

使用同一套 Flutter SDK 提供的 Dart 命令，从项目根目录执行：

```sh
dart doc
```

打开 `doc/api/index.html`，通过库索引或搜索查看 `Bottle`、`GameController`、`BfsResult` 和 `WaterGeometryCalculator` 等公开 API。生成目录 `doc/api/` 已由 Git 忽略。本文档所在的 `docs/` 保存手写技术文档。

维护 API 说明时使用 `///`，用 `[Identifier]` 引用当前作用域中可解析的 Dart 标识符。页面私有方法的协作流程见[对局流程](game_flow.md)和[动画说明](animation.md)。

## 调试

对局页创建 `GameDebugConfig` 时开启了 `solver`，可在控制台查看 BFS 搜索统计。 `game`、`animation`、`water` 和 `async` 控制相关日志，`visual` 控制棋盘上的连接点与液面标记。
