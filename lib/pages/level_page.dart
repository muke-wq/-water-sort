//关卡选择页面
import 'package:flutter/material.dart';
//import 'package:game/models/bottle.dart';
import 'package:game/models/data.dart';
//import 'package:game/models/level.dart';
//import 'package:game/models/level.dart';
import 'package:game/pages/in_game_page.dart';

class LevelInterface extends StatefulWidget {
  const LevelInterface({super.key});

  @override
  State<LevelInterface> createState() => _LevelInterface();
}

class _LevelInterface extends State<LevelInterface> {
  @override
  void initState() {
    //reateLevelController level = CreateLevelController(LevelManager.levels.length + 1, LevelTemplate(6, 1, 50));
    //LevelManager.levels.add(level.createLevel());
    //LevelManager.levels.last.unlocked = true;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    //final size = MediaQuery.of(context).size;
    //double width = size.width;
    //double height = size.height;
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

              itemCount: LevelManager.levels.length,

              itemBuilder: (context, index) {
                return ElevatedButton(
                  onPressed: LevelManager.levels[index].unlocked
                      ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => InGameInterface(
                                level: LevelManager.levels[index],
                              ),
                            ),
                          ).then((_) {
                            setState(() {});
                          });
                        }
                      : null,
                  child: //index + 1 == LevelManager.levels.length
                      //? Text("+"):
                      Text(
                        LevelManager.levels[index].unlocked
                            ? "${index + 1}"
                            : "🔒",
                      ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
