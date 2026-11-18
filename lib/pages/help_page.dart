import 'package:flutter/material.dart';
import 'package:game/widgets/tutorial_video.dart';

/// 展示游戏视频演示，由对局页的教程区域打开。
class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('游戏帮助'),
        backgroundColor: Colors.pinkAccent,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Center(child: Text('倒水操作演示:', style: TextStyle(fontSize: 18))),
          const SizedBox(height: 12),
          const TutorialVideo(),
        ],
      ),
    );
  }
}
