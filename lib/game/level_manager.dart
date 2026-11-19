import 'package:game/models/bottle.dart';
import 'package:game/models/level.dart';

/// 保存固定关卡和应用运行期间的完成、解锁标记。
class LevelManager {
  static List<Level> levels = [
    Level(
      1,
      [
        Bottle([ColorType.yellow, ColorType.yellow, ColorType.yellow]),
        Bottle([ColorType.yellow]),
        Bottle([
          ColorType.yellow,
          ColorType.yellow,
          ColorType.yellow,
          ColorType.yellow,
        ]),
      ],
      unlocked: true,
      completed: false,
    ),
    Level(
      2,
      [
        Bottle([
          ColorType.yellow,
          ColorType.green,
          ColorType.blue,
          ColorType.yellow,
        ]),
        Bottle([
          ColorType.green,
          ColorType.blue,
          ColorType.green,
          ColorType.blue,
        ]),
        Bottle([
          ColorType.green,
          ColorType.blue,
          ColorType.yellow,
          ColorType.yellow,
        ]),
        Bottle([]),
        Bottle([]),
      ],
      unlocked: false,
      completed: false,
    ),
    Level(
      3,
      [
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
      ],
      unlocked: false,
      completed: false,
    ),
    Level(
      4,
      [
        Bottle([ColorType.red]),
        Bottle([
          ColorType.blue,
          ColorType.blue,
          ColorType.red,
          ColorType.yellow,
        ]),
        Bottle([ColorType.green, ColorType.yellow]),
        Bottle([ColorType.yellow, ColorType.red]),
        Bottle([
          ColorType.red,
          ColorType.red,
          ColorType.yellow,
          ColorType.green,
        ]),
        Bottle([ColorType.red, ColorType.green, ColorType.blue, ColorType.red]),
        Bottle([ColorType.green, ColorType.red, ColorType.blue]),
      ],
      unlocked: false,
      completed: false,
    ),
  ];

  /// 根据从 1 开始的连续编号返回下一关，越界时返回 `null`。
  static Level? getNextLevel(int currentLevelId) {
    final nextIndex = currentLevelId;

    if (nextIndex < 0 || nextIndex >= levels.length) {
      return null;
    }

    return levels[nextIndex];
  }

  ///完成当前关卡
  static void completeLevel(int currentLevelId) {
    final currentIndex = currentLevelId - 1;

    if (currentIndex < 0 || currentIndex >= levels.length) {
      return;
    }

    levels[currentIndex].completed = true;

    //解锁下一关
    final nextLevel = getNextLevel(currentLevelId);
    if (nextLevel != null) {
      nextLevel.unlocked = true;
    }
  }

  ///获取关卡进度
  ///
  ///返回最后一个解锁的关卡
  static Level getLatestUnlockedLevel () {
    return levels.lastWhere(
      (level) => level.unlocked == true,
      orElse: () => levels.first,
    );
  }
}
