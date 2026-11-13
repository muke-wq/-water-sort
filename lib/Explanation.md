# 目录结构
``` c
lib/
 ├ main.dart    //主运行文件
 ├ models/      //功能模块
 |    BFS.dart     //BFS计算解
 │    bottle.dart  //瓶子
 |    data.dart    //暂存游戏关卡
 │    level.dart   //关卡
 │    step.dart    //步骤
 │
 ├ game/        //游戏控制
 │    game_controller.dart  //游戏控制
 │    game_status.dart      //状态
 │
 ├ animation/   //动画(未使用)
 │    pour_animation.dart   //倒水动画
 │    liquid_animation.dart //液体动画
 │
 ├ widgets/     //组件
 │    bottle_widget.dart    //瓶子组价
 │    paint_stream_widget.dart  //水流组件
 |    debugPoint_widget.dart  //位置标识
 │
 └ pages/       //页面
      game_page.dart        //游戏主页面
      level_page.dart       //关卡页面
      in_game_page.dart        //游戏内页面
```