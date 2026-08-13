//瓶子状态  等待 移动 旋转 倒水 回正 复位
enum GameStatus { ready, moving, rotate, pouring, recovery, returning, win }

//转移液体状态  等待 转移 完成
enum WaterStatus { ready, flow, done }