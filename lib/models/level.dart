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
