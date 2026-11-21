//关卡选择页面

import 'package:flutter/material.dart';
import 'package:game/game/level_manager.dart';
import 'package:game/models/level.dart';
import 'package:game/pages/in_game_page.dart';

/// 显示关卡编号、通关或锁定图标的按钮。
///
/// 点击行为由 [onTap] 决定。
class LevelButton extends StatelessWidget {
  final Level level;
  final int index;
  final VoidCallback? onTap;

  const LevelButton({
    required this.level,
    required this.index,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 227, 235, 217),
          borderRadius: BorderRadius.circular(12),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Center(
            child: level.unlocked
                ? level.completed
                      ? const Icon(
                          Icons.celebration_sharp,
                          color: Color(0xff313846),
                        )
                      : Text("${index + 1}")
                : const Icon(Icons.lock, color: Color(0xff313846)),
          ),
        ),
      ),
    );
  }
}

/// 列出已加载的关卡，并在返回时刷新进度图标。
class LevelInterface extends StatefulWidget {
  const LevelInterface({super.key});

  @override
  State<LevelInterface> createState() => _LevelInterface();
}

class _LevelInterface extends State<LevelInterface> {
  late final int itemCount;
  @override
  void initState() {
    super.initState();
    itemCount = LevelManager.levels.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: const Color(0xffC6D8AF),
        title: Text(
          "关卡选择",
          style: const TextStyle(
            fontSize: 20,
            letterSpacing: 3,
            color: Color(0xff313846),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              color: const Color(0xffF2D9B3),
              child: GridView.builder(
                padding: const EdgeInsets.all(10),

                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                ),

                itemCount: itemCount,

                itemBuilder: (context, index) {
                  return LevelButton(
                    level: LevelManager.levels[index],
                    index: index,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) {
                            return InGameInterface(
                              level: LevelManager.levels[index],
                              massage: '选关',
                            );
                          },
                        ),
                      );

                      if (!mounted) return;

                      setState(() {});
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
