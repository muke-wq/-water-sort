import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:game/models/level.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 从应用资源加载固定关卡，并使用本地偏好设置保存完成和解锁进度。
class LevelManager {
  /// 按资源顺序排列的关卡，由 [initialize] 填充。
  static List<Level> levels = [];

  /// 返回当前关卡定义的 JSON 结构。
  static List<dynamic> levelsToJson() {
    return levels.map((level) => level.toJson()).toList();
  }

  /// 返回当前解锁和通关的关卡 ID 列表，供 [saveProgress] 序列化。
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

  /// 将关卡定义导出到本地偏好设置的 `levels` 键。
  ///
  /// 应用启动时，[loadLevels] 仍读取打包的关卡资源。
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

  /// 将当前解锁和通关进度写入 `game_progress`。
  ///
  /// 捕获到的存档异常记录到调试日志。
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

  /// 从 `game_progress` 恢复当前关卡的解锁和通关标记。
  ///
  /// 首次读取时解锁首关并保存初始进度。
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

  /// 返回从 `assets/data/levels.json` 解码的关卡列表。
  ///
  /// 读取或解析失败时记录并重新抛出异常。
  static Future<List<Level>> loadLevels() async {
    try {
      final jsonString = await rootBundle.loadString('assets/data/levels.json');

      final List<dynamic> jsonData = jsonDecode(jsonString);

      return jsonData.map((item) => Level.fromJson(item)).toList();
     
    } catch (e, stackTrace) {
      debugPrint("关卡加载或解析失败：$e");
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }

  /// 替换 [levels] 为打包资源中的列表，再恢复本地进度。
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

  /// 标记当前关卡通关、解锁下一关并保存进度。
  ///
  /// [currentLevelId] 超出从 1 开始的关卡编号范围时直接返回。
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

  /// 返回 [levels] 中最后一个已解锁的关卡。
  ///
  /// 若均未解锁则返回首关。调用前须加载非空关卡列表。
  static Level getLatestUnlockedLevel() {
    return levels.lastWhere(
      (level) => level.unlocked == true,
      orElse: () => levels.first,
    );
  }
}
