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

  /// 从 `id` 和 `bottles` 解析关卡，进度字段采用默认值。
  factory Level.fromJson(Map<String, dynamic> json) {
      return Level(
        json['id'] as int,
        (json['bottles'] as List)
            .map((bottle) => Bottle.fromJson(bottle as List))
            .toList(),
      );
  }

  /// 将关卡定义转换为包含 `id` 和 `bottles` 的 JSON 结构。
  ///
  /// 解锁和完成标记由独立的进度存档保存。
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bottles': bottles.map((bottle) => bottle.toJson()).toList(),
    };
  }

  /// 复制瓶组并保留解锁与完成标记。
  Level copy() =>
      Level(id, copyBottles(bottles), unlocked: unlocked, completed: completed);
}
