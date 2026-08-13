import 'package:game/models/bottle.dart';

//存储固定关卡
class Level {
  int id;
  List<Bottle> bottles;
  int columns;
  Level(this.id, this.bottles, [this.columns = 4]);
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