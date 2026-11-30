# 目录结构

模块职责与开发流程见[文档索引](../docs/index.md)。

``` mermaid
---
config:
      treeView:
            showIcons: true
      themeVariables:
            treeView:
                  labelFontSize: '20px'
                  labelColor: '#ffffff'
                  lineColor: '#ffffff'
                  iconColor: '#ffffff'
---
treeView-beta
      lib/
            main.dart ##主运行文件
            models/     ##数据模型
                  bottle.dart  ##瓶子类
                  level.dart  ##关卡类
                  step.dart    ##已走步骤类
                  move.dart    ##可用步骤类
                  icon.dart    ##图标数据类
            game/        ##游戏逻辑
                  game_controller.dart  ##游戏控制
                  game_status.dart      ##游戏状态
                  create_level_controller.dart  ##关卡生成控制
                  bfs_solver.dart       ##bfs求解
                  level_manager.dart    ##关卡数据
            animation/   ##动画
                  animated_bottle.dart   ##动画瓶子类
                  water_geometry.dart    ##水体相关计算
            widgets/     ##组件
                  bottle_widget.dart    ##静态瓶子组价
                  paint_stream_widget.dart  ##水柱状态与未接入的绘制组件
                  debug_widget.dart  ##调试点与色块
                  animated_bottle_widget.dart  ##动画瓶子
                  tutorial_video.dart  ##教程视频组件
            pages/       ##页面
                  game_page.dart        ##游戏主页面
                  level_page.dart       ##关卡页面
                  in_game_page.dart     ##游戏内页面
                  help_page.dart    ##帮助页面
            layout/     ##布局
                  board_layout.dart    ##游戏区域布局
            debug/     ##调试
                  game_debug_config.dart   ##调试项
            tutorial/
                  tutorial_controller.dart      ##关卡教程数据



```
