import 'package:flutter/material.dart';
import 'package:game/game/level_manager.dart';
import 'package:game/pages/game_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    ///等待初始化关卡数据
    await LevelManager.initialize();
  } catch (e,stackTrace) {
    debugPrint('关卡或进度文件异常: [$e]');
    debugPrintStack(stackTrace: stackTrace);
  } 

  runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: MainInterface()));
}
