//关卡选择页面
import 'package:flutter/material.dart';
import 'package:game/pages/in_game_page.dart';

class LevelInterface extends StatelessWidget {
  const LevelInterface({super.key});

  final int maxCurrentLevel = 28;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    double width = size.width;
    double height = size.height;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.deepOrangeAccent,
        title: Text("关卡选择"),
      ),
      body: Column(
        children: [
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.all(10),

              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
              ),

              itemCount: maxCurrentLevel,

              itemBuilder: (context, index) {
                return ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            InGameInterface(currentLevel: index),
                      ),
                    );
                  },

                  child: Text("${index + 1}"),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}