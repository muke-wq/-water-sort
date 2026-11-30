import 'package:flutter/material.dart';
import 'package:game/game/level_manager.dart';
import 'package:game/models/level.dart';
import 'package:game/pages/in_game_page.dart';
import 'package:game/pages/level_page.dart';

/// 游戏首页，提供继续已解锁关卡和打开关卡列表的入口。
class MainInterface extends StatefulWidget {
  const MainInterface({super.key});
  @override
  State<MainInterface> createState() => _MainInterface();
}

class _MainInterface extends State<MainInterface> {
  Level get levelProgress => LevelManager.getLatestUnlockedLevel();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    double width = size.width;
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 48, 46, 46),
      body: Container(
        decoration: BoxDecoration(
          border: Border.all(width: width * 0.03, color: Color(0xff313846)),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final boardWidth = constraints.maxWidth;
            final boardHeight = constraints.maxHeight;

            final waterWidth = boardWidth;
            final waterHeight = boardHeight / 4;

            return Column(
              children: [
                Container(
                  width: waterWidth,
                  height: waterHeight,
                  color: const Color(0xffEFA48B),
                ),
                Container(
                  width: waterWidth,
                  height: waterHeight,
                  color: const Color(0xffF2D9B3),
                  child: Center(
                    child: Text(
                      '排序游戏',
                      style: TextStyle(
                        fontSize: 28,
                        letterSpacing: 12,
                        color: const Color(0xff313846),
                      ),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => InGameInterface(
                          level: levelProgress,
                          massage: "首页",
                        ),
                      ),
                    );

                    if (!mounted) return;

                    setState(() {});
                  },
                  child: Container(
                    width: waterWidth,
                    height: waterHeight,
                    color: const Color(0xffA3DCCD),
                    child: Center(
                      child: Text(
                        "开始游戏\n第${levelProgress.id}关 ",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18, letterSpacing: 8),
                      ),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) {
                          return LevelInterface();
                        },
                      ),
                    );
                    if (!mounted) return;

                    setState(() {});
                  },
                  child: Container(
                    width: waterWidth,
                    height: waterHeight,
                    color: const Color(0xffC6D8AF),
                    child: Center(
                      child: Text(
                        "关卡列表 ",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18, letterSpacing: 8),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
