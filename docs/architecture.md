# 项目架构

`lib/main.dart` 等待 `LevelManager.initialize()` 加载关卡并恢复本地进度，再创建以 `MainInterface` 为首页的 `MaterialApp`。初始化抛出异常时，入口记录错误和堆栈后仍创建首页。首页可以直接进入列表中最后一个已解锁的关卡，也可打开 `LevelInterface` 后选关。两个入口都进入 `InGameInterface`。对局页的私有状态串联输入、求解、动画与界面刷新，`GameController` 保存活跃棋盘及历史。

| 目录 | 文件与职责 |
| --- | --- |
| `models/` | `bottle.dart` 定义 `Bottle`、`ColorType`、倒水函数与瓶子完成判定。`level.dart` 定义关卡数据 `Level`。两者提供 JSON 转换。`move.dart` 的 `Move` 表示候选动作，`step.dart` 的 `Step` 保存已提交动作及颜色。`icon.dart` 的 `IconProperties` 保存完成图标的尺寸和间距。 |
| `game/` | `game_controller.dart` 的 `GameController` 持有实时棋盘、历史与胜利判定。`game_status.dart` 定义 `GameStatus` 和 `WaterStatus`。`level_manager.dart` 的 `LevelManager` 加载固定关卡并读写本地进度。`bfs_solver.dart` 执行搜索，返回 `BfsResult`。`create_level_controller.dart` 中的 `CreateLevelController` 和 `LevelTemplate` 用于实验性关卡生成。 |
| `animation/` | `animated_bottle.dart` 的 `AnimatedBottle` 保存动画瓶状态。`water_geometry.dart` 的 `WaterGeometryCalculator` 计算两段水柱，返回 `WaterFlowGeometry`。 |
| `layout/` | `board_layout.dart` 的 `ArrangementSolver` 选择 `ArrangementScheme`，`BoardLayout` 将其转换为各瓶所在布局项的 `BottlePlacement`。 |
| `widgets/` | `bottle_widget.dart` 提供瓶框、水块和静态瓶。`animated_bottle_widget.dart` 渲染动画副本。`paint_stream_widget.dart` 中的 `Water` 保存水柱状态。`debug_widget.dart` 提供调试点和色块。`tutorial_video.dart` 的 `TutorialVideo` 管理帮助页中的视频播放。 |
| `pages/` | `game_page.dart` 提供首页。`level_page.dart` 提供选关页与 `LevelButton`。`in_game_page.dart` 编排对局并定义 `PourSide` 与 `selectPourSide()`。`help_page.dart` 的 `HelpPage` 由教程区打开并承载视频。 |
| `tutorial/` | `tutorial_controller.dart` 定义 `TutorialStep`、`LevelTutorial` 和按关卡编号索引的 `tutorials`，对局页据此读取教程文案。 |
| `debug/` | `game_debug_config.dart` 提供游戏、动画、水柱、求解、异步和可视化开关。 |

仓库包含 `android/`、`ios/`、`linux/`、`macos/`、`web/` 和 `windows/` 平台工程。`assets/` 保存关卡 JSON、SVG 界面图标、PNG 图片与教程视频，相关路径由 `pubspec.yaml` 注册。`image/` 保存根目录 README 使用的截图和演示素材。手写文档位于 `docs/`，`lib/Explanation.md` 提供源码目录索引，`doc/api/` 由 Dartdoc 生成。

```mermaid
flowchart LR
    Main["main.dart"] --> Pages["pages"]
    Pages --> Game["game"]
    Pages --> Layout["layout"]
    Pages --> Animation["animation"]
    Pages --> Widgets["widgets"]
    Pages --> Debug["debug"]
    Pages --> Models["models"]
    Pages --> Tutorial["tutorial"]
    Pages --> Svg["flutter_svg"]
    Main --> Game
    Game --> Models
    Game --> LevelAsset["assets/data/levels.json"]
    Game --> Preferences["shared_preferences"]
    Animation --> Models
    Animation -->|"读取 PourSide"| Pages
    Widgets --> Models
    Widgets --> Layout
    Widgets --> Video["video_player"]
    Widgets --> Svg
```

对局页持有关卡初始数据的副本，`GameController.bottles` 使用独立的瓶组。正常倒水在动画结束后提交颜色变更，撤销直接恢复两瓶的颜色，重置则以初始数据的副本替换活跃瓶组。求解使用棋盘快照，动画在副本上改变液面，并临时设置真实瓶子的 `transparent`。 `Bottle.copy()` 复制颜色列表，`transparent` 采用新对象的默认值 `false`。 `Level.copy()` 也复制瓶组，同时保留关卡的解锁和完成标记。

`ArrangementSolver` 按每行最大瓶数枚举排列。缩放限制在原尺寸以内，优先考虑缩放比例至少为 0.90 的方案，否则选取距最大缩放比例不超过 0.02 的方案，再按宽高匹配度与行均衡评分。宽棋盘提高宽高匹配权重。`BoardLayout` 在求解时从可用宽、高分别扣除半个布局项的宽、高，并在完整棋盘内居中各行。显示完成图标时，布局项包含图标、间距和瓶体，对局页从中换算出动画使用的瓶体坐标。操作区窄于 420 逻辑像素时使用两列按钮，其余宽度使用四列。

随机关卡生成器从满同色瓶和空瓶开始，按权重抽取单格转移以混合颜色，排除上一对瓶子的两个方向。它保留作未来随机生成关卡的实验实现，当前选关流程仅使用固定关卡。`createLevel()` 会清空并重新填充生成器的瓶组，返回的 `Level` 持有同一列表。用同一生成器再次生成会改变之前返回的瓶组。当前生成流程没有 BFS 可解性检查。

对局页使用 `GameDebugConfig()` 的默认设置，各开关均关闭。`visual` 可显示瓶口参考位置、水柱连接点、接收液面和接收瓶两侧留白。水柱由对局页的 `AnimatedContainer` 绘制，`PaintStreamWidget` 当前未接入。
