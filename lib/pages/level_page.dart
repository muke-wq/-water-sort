//关卡选择页面
import 'package:flutter/material.dart';
import 'package:game/game/level_manager.dart';
import 'package:game/pages/in_game_page.dart';

class LevelInterface extends StatefulWidget {
  const LevelInterface({super.key});

  @override
  State<LevelInterface> createState() => _LevelInterface();
}

class _LevelInterface extends State<LevelInterface> {
  @override
  void initState() {
    // CreateLevelController level = CreateLevelController(LevelManager.levels.length + 1, LevelTemplate(6, 1, 50));
    // LevelManager.levels.add(level.createLevel());
    // LevelManager.levels.last.unlocked = true;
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
        backgroundColor: const Color(0xffC6D8AF),
        title: Text(
          "关卡选择",
          style: TextStyle(
            fontSize: 20,
            letterSpacing: 3,
            color: const Color(0xff313846),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              color: const Color(0xffF2D9B3),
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
                                  massage: "选关",
                                ),
                              ),
                            ).then((_) {
                              setState(() {});
                            });
                          }
                        : null,
                    child: //index + 1 == LevelManager.levels.length
                        //? Text("+"):
                        LevelManager.levels[index].unlocked
                        ? LevelManager.levels[index].completed
                              ? Icon(Icons.celebration_sharp,color: const Color(0xff313846),)
                              : Text("${index + 1}")
                        : Icon(Icons.lock,color: const Color(0xff313846),),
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
