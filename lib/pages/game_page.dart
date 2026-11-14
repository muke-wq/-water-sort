import 'package:flutter/material.dart';
import 'package:game/pages/level_page.dart';

//主界面
class MainInterface extends StatelessWidget {
  const MainInterface({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    double width = size.width;
    double height = size.height;
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 48, 46, 46),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          //SizedBox(width: width, height: height * 0.25),
          Container(
            color: const Color.fromARGB(159, 174, 247, 143),
            width: width,
            height: height * 0.4,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [Text("排"), Text("序"), Text("游"), Text("戏")],
            ),
          ),
          ElevatedButton(
            style: ButtonStyle(),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) {
                    return LevelInterface();
                  },
                ),
              );
            },
            child: Text("开始游戏"),
          ),
        ],
      ),
    );
  }
}
