import 'package:game/models/bottle.dart';
import 'package:game/models/level.dart';

///存储关卡数据
class LevelManager {
  static List<Level> levels = [
    Level(1, [
      Bottle([ColorType.red]),
      Bottle([ColorType.blue, ColorType.blue, ColorType.red, ColorType.yellow]),
      Bottle([ColorType.green, ColorType.yellow]),
      Bottle([ColorType.yellow, ColorType.red]),
      Bottle([ColorType.red, ColorType.red, ColorType.yellow, ColorType.green]),
      Bottle([ColorType.red, ColorType.green, ColorType.blue, ColorType.red]),
      Bottle([ColorType.green, ColorType.red, ColorType.blue]),
    ], unlocked: true),
    Level(2, [
      Bottle([ColorType.red, ColorType.red, ColorType.red]),
      Bottle([ColorType.red]),
      Bottle([]),
      Bottle([]),
      Bottle([]),
      Bottle([]),
      Bottle([]),
      Bottle([]),
      Bottle([]),
      Bottle([]),
      Bottle([]),
    ], unlocked: true),
    Level(3, [
      Bottle([ColorType.red, ColorType.red, ColorType.red, ColorType.yellow]),
      Bottle([ColorType.red, ColorType.red, ColorType.blue]),
      Bottle([ColorType.blue]),
      Bottle([ColorType.blue, ColorType.blue, ColorType.blue, ColorType.red]),
      Bottle([
        ColorType.green,
        ColorType.green,
        ColorType.green,
        ColorType.red,
      ]),
      Bottle([ColorType.yellow, ColorType.yellow, ColorType.blue]),
      Bottle([ColorType.blue]),
      Bottle([
        ColorType.green,
        ColorType.red,
        ColorType.yellow,
        ColorType.blue,
      ]),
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
