import 'package:game/models/bottle.dart';

///存储固定关卡
///
///- [id]：关卡id
///- [bottles]：瓶子数据
///- [unlocked]：关卡锁
///- [completed]：关卡已通关
class Level {
  final int id;
  final List<Bottle> bottles;
  bool unlocked;
  bool completed;
  Level(this.id, this.bottles, {this.unlocked = false, this.completed = false});

  Level copy() =>
      Level(id, copyBottles(bottles), unlocked: unlocked, completed: completed);
}

//Random level template
//随机关卡模版
class LevelTemplate {
  int colorCount;
  int emptyCount;
  int times;
  LevelTemplate(this.colorCount, this.emptyCount, [this.times = 50]);
}

class Move {
  int from;
  int to;
  int source;
  Move(this.from, this.to, [this.source = 0]);
}
