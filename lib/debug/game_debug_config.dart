
/// 对局页的日志和可视化开关，默认全部关闭。
class GameDebugConfig {
  //游戏状态
  bool game;

  //动画过程
  bool animation;

  //水柱计算
  bool water;

  //BFS 求解
  bool solver;

  //异步任务
  bool async;

  //可视化调试(调试点)
  bool visual;

  GameDebugConfig({
    this.game = false,
    this.animation = false,
    this.water = false,
    this.solver = false,
    this.async = false,
    this.visual = false,
  });
}
