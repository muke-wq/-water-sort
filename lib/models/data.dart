import 'package:game/models/bottle.dart';
import 'package:game/models/level.dart';

///存储关卡数据
class LevelManager {
  static List<Level> levels = [
    Level(1, [
      Bottle([ColorType.red, ColorType.blue, ColorType.green, ColorType.red]),
      Bottle([
        ColorType.blue,
        ColorType.yellow,
        ColorType.red,
        ColorType.green,
      ]),
      Bottle([
        ColorType.green,
        ColorType.red,
        ColorType.yellow,
        ColorType.blue,
      ]),
      Bottle([
        ColorType.yellow,
        ColorType.green,
        ColorType.blue,
        ColorType.yellow,
      ]),
      Bottle([]),
      Bottle([]),
    ], unlocked: true),
    Level(2, [
      Bottle([ColorType.red, ColorType.red, ColorType.red]),
      Bottle([ColorType.red]),
      Bottle([]),
      Bottle([]),
    ], unlocked: true),
  ];

  static bool isCompleted(int index) {
    if (index <= levels.length - 1) {
      levels[index].completed = true;
      return true;
    }
    return false;
  }

  static bool unlockLevels(int index) {
    if (index <= levels.length - 1) {
      levels[index].unlocked = true;
      return true;
    }
    return false;
  }

  static void addLevel(Level level) {
    levels.add(level);
  }
}
