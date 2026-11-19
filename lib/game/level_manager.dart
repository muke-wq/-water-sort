import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:game/models/level.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 保存固定关卡和应用运行期间的完成、解锁标记。
class LevelManager {
  static List<Level> levels = [];

  ///将所有关卡数据转换为json格式
  static List<dynamic> levelsToJson() {
    return levels.map((level) => level.toJson()).toList();
  }

  ///将所有关卡进度转换为json格式
  static Map<String, dynamic> progressToJson() {
    return {
      'unlockedLevelIds': levels
          .where((level) => level.unlocked)
          .map((level) => level.id)
          .toList(),
      'completedLevelIds': levels
          .where((level) => level.completed)
          .map((level) => level.id)
          .toList(),
    };
  }

  ///导出所有关卡
  static Future<void> saveLevels() async {
    try {
      final pref = await SharedPreferences.getInstance();

      await pref.setString('levels', jsonEncode(LevelManager.levelsToJson()));
    } catch (e, stackTrace) {
      debugPrint("文件异常：$e");
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }

  ///保存关卡进度
  static Future<void> saveProgress() async {
    try {
      final pref = await SharedPreferences.getInstance();

      await pref.setString(
        'game_progress',
        jsonEncode(LevelManager.progressToJson()),
      );
    } catch (e, stackTrace) {
      debugPrint("文件异常：$e");
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  /// 读取关卡进度
  static Future<void> loadProgress() async {
    final pref = await SharedPreferences.getInstance();

    final jsonString = pref.getString('game_progress');
    try {
      if (jsonString == null) {
        if (levels.isNotEmpty) {
          levels.first.unlocked = true;
        }

        await saveProgress();
        return;
      }

      final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;

      // 获取解锁和通关的关卡 ID
      final unlockedIds = (jsonData['unlockedLevelIds'] as List<dynamic>)
          .cast<int>();

      final completedIds = (jsonData['completedLevelIds'] as List<dynamic>)
          .cast<int>();

      // 建立 ID 与关卡对象的映射
      final levelMap = {for (final level in levels) level.id: level};

      ///重置所有关卡进度
      for (final level in levels) {
        level.unlocked = false;
        level.completed = false;
      }

      // 恢复解锁状态
      for (final id in unlockedIds) {
        final level = levelMap[id];
        if (level != null) {
          level.unlocked = true;
        }
      }

      //恢复通关状态
      for (final id in completedIds) {
        final level = levelMap[id];
        if (level != null) {
          level.completed = true;
        }
      }
    } on TypeError {
      debugPrint("数据格式错误");
    } catch (e, stackTrace) {
      debugPrint("数据异常：$e");
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }

  ///从levels.json加载关卡
  static Future<List<Level>> loadLevels() async {
    try {
      final jsonString = await rootBundle.loadString('assets/data/levels.json');

      final List<dynamic> jsonData = jsonDecode(jsonString);

      return jsonData.map((item) => Level.fromJson(item)).toList();
      ;
    } catch (e, stackTrace) {
      debugPrint("关卡加载或解析失败：$e");
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }

  ///初始化关卡
  static Future<void> initialize() async {
    try {
      LevelManager.levels = await loadLevels();
      await loadProgress();
    } catch (e, stackTrace) {
      debugPrint("关卡加载或解析失败：$e");
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }

  /// 根据从 1 开始的连续编号返回下一关，越界时返回 `null`。
  static Level? getNextLevel(int currentLevelId) {
    final nextIndex = currentLevelId;

    if (nextIndex < 0 || nextIndex >= levels.length) {
      return null;
    }

    return levels[nextIndex];
  }

  ///完成当前关卡
  static Future<void> completeLevel(int currentLevelId) async {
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

    await saveProgress();
  }

  ///获取关卡进度
  ///
  ///返回最后一个解锁的关卡
  static Level getLatestUnlockedLevel() {
    return levels.lastWhere(
      (level) => level.unlocked == true,
      orElse: () => levels.first,
    );
  }
}
