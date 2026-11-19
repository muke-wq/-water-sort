import 'package:flutter/material.dart';
import 'package:game/game/level_manager.dart';
import 'package:game/pages/game_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  ///等待初始化关卡数据
  await LevelManager.initialize();

  runApp(const MaterialApp(home: MainInterface()));
}
