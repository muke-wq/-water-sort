import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

void main() {
  runApp(const MaterialApp(home: MainInterface()));
}

//***************************************//
//  类、类方法和类型
//***************************************//

//颜色种类
enum ColorType { red, blue, green, yellow }

//瓶子状态  等待 移动 旋转 倒水 回正 复位
enum GameStatus { ready, moving, rotate, pouring, recovery, returning, win }

//转移液体状态  等待 转移 完成
enum WaterStatus { ready, flow, done }

//解析颜色枚举
Color typeToColor(ColorType color) {
  switch (color) {
    case ColorType.red:
      return Colors.red;
    case ColorType.blue:
      return Colors.blue;
    case ColorType.green:
      return Colors.green;
    case ColorType.yellow:
      return Colors.yellow;
  }
}

//瓶子
class Bottle {
  static const capacity = 4;
  List<ColorType> colors;
  Bottle(this.colors);

  Bottle copy() {
    return Bottle(List.from(colors));
  }
}

//复制瓶子组
List<Bottle> copyBottles(List<Bottle> source) {
  return source.map((bottle) => bottle.copy()).toList();
}

//步骤
class Step {
  int from;
  int to;
  int quantity;
  ColorType color;
  Step(this.from, this.to, this.quantity, this.color);
}

//存储固定关卡
class Level {
  int id;
  List<Bottle> bottles;
  int columns;
  Level(this.id, this.bottles, [this.columns = 4]);
}

//Random level template
//随机关卡模版
class LevelTemplate {
  int colorCount;
  int emptyCount;
  int times;
  LevelTemplate(this.colorCount, this.emptyCount, [this.times = 50]);
}

class Move {
  int from;
  int to;
  int source;
  Move(this.from, this.to, [this.source = 0]);
}

//颜料块数据
class Water {
  double height;
  double width;
  double angle = 0.0;

  Offset positioned = Offset.zero;

  Water(this.height, this.width);
}
// class Offset {
//   double dx;
//   double dy;
//   Offset(this.dx, this.dy);
// }

//***************************************//
//  瓶子相关逻辑
//***************************************//

//Judgment of pouring water
//判断能不能倒
//pour 倒的瓶子
//receive 接的瓶子
bool canPourTo(Bottle pour, Bottle receive) {
  if (pour.colors.isEmpty) {
    //倒的瓶子是空的 不能倒
    return false;
  }

  if (receive.colors.length == Bottle.capacity) {
    //接的瓶子满 不能倒
    return false;
  }

  if (receive.colors.isEmpty) {
    //接的瓶子是空的 能倒
    return true;
  }

  return pour.colors.last == receive.colors.last; //判断表面颜色一样 一样就能倒
}

//动画数据
class AnimationData {
  int? from;
  int? to;

  double angle = 0;

  bool showWater = false;

  //Offset waterPosition = Offset.zero;
}

//游戏控制类
class GameController {
  //游戏状态
  GameStatus status = GameStatus.ready;
  //颜料块状态
  WaterStatus waterStatus = WaterStatus.ready;

  //瓶子数据
  List<Bottle> bottles;

  List<Step> steps = [];

  List<Move> moves = [];

  List<Move> canMoves = [];

  AnimationData animation = AnimationData();

  GameController({required this.bottles});

  //***************************************//
  //  瓶子相关逻辑
  //***************************************//

  //Judgment of pouring water
  //判断能不能倒
  //pour 倒的瓶子
  //receive 接的瓶子
  bool canPourToIndex(int pourIndex, int receiveIndex) {
    return canPourTo(bottles[pourIndex], bottles[receiveIndex]);
  }

  //可以倒多少颜料
  int pourWaterQuantity(int pourIndex, int receiveIndex) {
    if (!canPourToIndex(pourIndex, receiveIndex)) {
      return 0;
    }

    int count = countTopColor(pourIndex);

    int space = Bottle.capacity - bottles[receiveIndex].colors.length; //剩余空间

    return count < space ? count : space; //可以倒的数量
  }

  //倒颜料
  int pouringWater(int pourIndex, int receiveIndex, [int? quantity]) {
    int moveCount = pourWaterQuantity(pourIndex, receiveIndex);
    if (moveCount == 0) {
      return 0;
    }

    if (quantity != null) //如果有指定倒颜料数量
    {
      for (int i = 0; i < quantity; i++) {
        bottles[receiveIndex].colors.add(
          bottles[pourIndex].colors.removeLast(),
        );
      }
      return quantity;
    }

    // int count = countTopColor(pourIndex);

    // int space = Bottle.capacity - bottles[receiveIndex].colors.length; //剩余空间

    // int moveCount = count < space ? count : space; //可以倒的数量

    for (int i = 0; i < moveCount; i++) {
      bottles[receiveIndex].colors.add(bottles[pourIndex].colors.removeLast());
    }

    return moveCount;
  }

  //计算表面相同颜色数量
  int countTopColor(int index) {
    if (bottles[index].colors.isEmpty) return 0;

    ColorType top = bottles[index].colors.last;

    int count = 0;

    for (int i = bottles[index].colors.length - 1; i >= 0; i--) {
      if (bottles[index].colors[i] == top) {
        count++;
      } else {
        break;
      }
    }

    return count;
  }

  //按模板生成完成状态
  void createSolvedLevel(LevelTemplate template) {
    //List<Bottle>
    //bottles = [];
    int colorCount = ColorType.values.length;

    for (int i = 0; i < template.colorCount; i++) {
      ColorType color = ColorType.values[i % colorCount];
      bottles.add(Bottle([color, color, color, color]));
    }

    for (int i = 0; i < template.emptyCount; i++) {
      bottles.add(Bottle([]));
    }
  }

  //当前可移动步骤集
  List<Move> getPossibleMoves() {
    List<Move> canMoves = [];
    for (int i = 0; i < bottles.length; i++) {
      for (int j = 0; j < bottles.length; j++) {
        if (i == j) {
          continue;
        }
        if (canPourToIndex(i, j)) {
          canMoves.add(Move(i, j));
        }
      }
    }
    return canMoves;
  }

  // Move scoreMove(Move move) {
  //   int score = 0;
  //   Bottle from = bottles[move.from];
  //   Bottle to = bottles[move.to];

  //   //倒入非空瓶
  //   if (to.colors.isNotEmpty) {
  //     score += 10;
  //   }

  //   //倒完产生混合
  //   if (from.colors.isNotEmpty) {
  //     if (from.colors.last != to.colors.last) {
  //       score += 20;
  //     }
  //   }

  //   //倒的数量多
  //   score += countTopColor(from);

  //   return score;
  // }

  //打乱
  // Step shuffleLevel(
  //   List<Bottle> bottles,
  //   List<(int, int)> move,
  //   Step previousStep,
  // ) {
  //   Random random = Random();
  //   int nb = random.nextInt(move.length);
  //   if (previousStep.from == move[nb].$2) {}
  //   pouringWater(move[nb].$1, move[nb].$2, 1);
  //   return Step(move[nb].$1, move[nb].$2, 1, bottles[move[nb].$2].colors.last);
  // }

  // //Random level
  // //生成随机关卡
  // void randomLevel(LevelTemplate template) {
  //   createSolvedLevel(template);
  // }

  //判断游戏胜利
  //所有瓶子 为空 或 颜色一致
  bool isWin() {
    return bottles.every(
      (bottle) =>
          bottle.colors.isEmpty ||
          bottle.colors.length == Bottle.capacity &&
              bottle.colors.every((color) => color == bottle.colors.first),
    );
  }
}

// //倒颜料
// int pouringWater(Bottle pour, Bottle receive, [int? quantity]) {
//   if (!canPourTo(pour, receive)) {
//     return 0;
//   }

//   if (quantity != null) //如果有指定倒颜料数量
//   {
//     for (int i = 0; i < quantity; i++) {
//       receive.colors.add(pour.colors.removeLast());
//     }
//     return quantity;
//   }

//   int count = countTopColor(pour);

//   int space = Bottle.capacity - receive.colors.length; //剩余空间

//   int moveCount = count < space ? count : space; //可以倒的数量

//   for (int i = 0; i < moveCount; i++) {
//     receive.colors.add(pour.colors.removeLast());
//   }

//   return moveCount;
// }

// //计算表面相同颜色数量
// int countTopColor(Bottle bottle) {
//   if (bottle.colors.isEmpty) return 0;

//   ColorType top = bottle.colors.last;

//   int count = 0;

//   for (int i = bottle.colors.length - 1; i >= 0; i--) {
//     if (bottle.colors[i] == top) {
//       count++;
//     } else {
//       break;
//     }
//   }

//   return count;
// }

// //按模板生成完成状态
// List<Bottle> createSolvedLevel(LevelTemplate template) {
//   List<Bottle> bottles = [];
//   int colorCount = ColorType.values.length;

//   for (int i = 0; i < template.colorCount; i++) {
//     ColorType color = ColorType.values[i % colorCount];
//     bottles.add(Bottle([color, color, color, color]));
//   }

//   for (int i = 0; i < template.emptyCount; i++) {
//     bottles.add(Bottle([]));
//   }
//   return bottles;
// }

// //当前可移动步骤集
// List<Move> getPossibleMoves(List<Bottle> bottles) {
//   List<Move> canMoves = [];
//   for (int i = 0; i < bottles.length; i++) {
//     for (int j = 0; j < bottles.length; j++) {
//       if (i == j) {
//         continue;
//       }
//       if (canPourTo(bottles[i], bottles[j])) {
//         canMoves.add(Move(i, j));
//       }
//     }
//   }
//   return canMoves;
// }

// int scoreMove(List<Bottle> bottles, Move move){

//   int score = 0;
//   Bottle from = bottles[move.from];
//   Bottle to = bottles[move.to];

//   //倒入非空瓶
//   if(to.colors.isNotEmpty){
//     score += 10;
//   }

//   //倒完产生混合
//   if(from.colors.isNotEmpty){
//     if(from.colors.last != to.colors.last){
//       score += 20;
//     }
//   }

//   //倒的数量多
//   score += countTopColor(from);

//   return score;
// }

// //打乱
// Step shuffleLevel(List<Bottle> bottles, List<(int, int)> move, Step previousStep) {
//   Random random = Random();
//   int nb = random.nextInt(move.length);
//   if(previousStep.from == move[nb].$2 ){

//   }
//   pouringWater(bottles[move[nb].$1], bottles[move[nb].$2], 1);
//   return Step(move[nb].$1, move[nb].$2, 1, bottles[move[nb].$2].colors.last);
// }

// //Random level
// //生成随机关卡
// List<Bottle> randomLevel(LevelTemplate template) {
//   List<Bottle> level = createSolvedLevel(template);
//   int count = 0;
//   List<Step> steps = [];
//   for (int i = 0; i < template.times; i++) {
//     steps.add(shuffleLevel(level, getPossibleMoves(level)));
//     count++;
//   }
//   print("打乱了$count次");
//   for (int i = 0; i < steps.length; i++) {
//     print("把${steps[i].from}倒进了${steps[i].to},倒了${steps[i].quantity}格${steps[i].color}");
//   }
//   return level;
// }

// //判断游戏胜利
// //所有瓶子 为空 或 颜色一致
// bool isWin(List<Bottle> bottles) {
//   return bottles.every(
//     (bottle) =>
//         bottle.colors.isEmpty ||
//         bottle.colors.length == Bottle.capacity &&
//             bottle.colors.every((color) => color == bottle.colors.first),
//   );
// }

//***************************************//
//  绘制瓶子组件
//***************************************//

//
class BottleWidget extends StatelessWidget {
  final Bottle bottle;
  final bool selected;

  const BottleWidget({super.key, required this.bottle, this.selected = false});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 200),
      transform: selected
          ? Matrix4.translationValues(0, -15, 0)
          : Matrix4.identity(),
      child: Container(
        padding: EdgeInsets.all(2),
        decoration: BoxDecoration(
          border: Border.all(
            width: selected ? 4 : 2,
            color: selected ? Colors.amber : Colors.black,
          ),
        ),
        width: 40,
        height: selected ? 124 : 120,
        child: Column(
          children: [
            ...List.generate(
              4 - bottle.colors.length,
              (index) => const SizedBox(width: 40, height: 28),
            ),

            ...bottle.colors.reversed.map(
              (color) =>
                  Container(width: 40, height: 28, color: typeToColor(color)),
            ),
          ],
        ),
      ),
    );
  }
}

class PaintStreamWidget extends StatelessWidget {
  final double widgetHeight;
  final double widgetWidth;
  final ColorType color;

  const PaintStreamWidget({
    super.key,
    required this.color,
    this.widgetHeight = 28,
    this.widgetWidth = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widgetWidth,
      height: widgetHeight,
      color: typeToColor(color),
    );
  }
}

//***************************************//
//  app界面
//***************************************//

//主界面
class MainInterface extends StatelessWidget {
  const MainInterface({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    double width = size.width;
    double height = size.height;
    return Scaffold(
      backgroundColor: Colors.grey,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          //SizedBox(width: width, height: height * 0.25),
          Container(
            color: const Color.fromARGB(162, 255, 86, 34),
            width: width,
            height: height * 0.4,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [Text("水"), Text("瓶"), Text("排"), Text("序")],
            ),
          ),
          ElevatedButton(
            style: ButtonStyle(),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) {
                    return const LevelInterface();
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

//关卡选择页面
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

//游戏界面
class InGameInterface extends StatefulWidget {
  final int currentLevel;
  const InGameInterface({super.key, required this.currentLevel});

  @override
  State<InGameInterface> createState() => _InGameInterface();
}

class _InGameInterface extends State<InGameInterface> {
  GameController level0 = GameController(bottles: []);

  List<Bottle> bottles = [];

  int? selectedBottle; //选择瓶子的下标

  Offset? movingPosition; //移动的位置

  double width = 0.0;
  double height = 0.0;

  ColorType? pouringColor; //倒的颜色

  //double waterWidth = 0.0;
  //double waterHeight = 0.0;

  //水块高度
  double waterHeight = 0.0;

  //在瓶内要移动的水
  Water moveWater = Water(0.0, 0.0);

  //倒水时的水柱
  Water waterColumn = Water(0.0, 0.0);

  //已完成移动的水
  Water movedWater = Water(0.0, 0.0);

  List<Level> levels = [
    Level(1, [
      Bottle([ColorType.red, ColorType.red, ColorType.blue, ColorType.yellow]),
      Bottle([ColorType.blue, ColorType.yellow, ColorType.red, ColorType.red]),
      Bottle([
        ColorType.yellow,
        ColorType.yellow,
        ColorType.blue,
        ColorType.yellow,
      ]),
      Bottle([ColorType.yellow, ColorType.red, ColorType.blue, ColorType.blue]),
      Bottle([ColorType.yellow, ColorType.red, ColorType.blue]),
      Bottle([ColorType.blue, ColorType.red]),
      Bottle([ColorType.red, ColorType.yellow, ColorType.blue]),
    ]),
    Level(2, [
      Bottle([]),
      Bottle([ColorType.blue, ColorType.yellow, ColorType.red, ColorType.red]),
      Bottle([
        ColorType.yellow,
        ColorType.yellow,
        ColorType.blue,
        ColorType.yellow,
      ]),
      Bottle([ColorType.yellow, ColorType.red, ColorType.blue, ColorType.blue]),
      Bottle([ColorType.red, ColorType.yellow, ColorType.blue]),
      Bottle([ColorType.blue, ColorType.red]),
      Bottle([ColorType.red, ColorType.yellow, ColorType.blue]),
    ]),
  ];

  Offset getBottlePosition(int index) {
    int column = index % 4; //
    int row = index ~/ 4;

    double offsetX = row % 2 == 0 ? 0 : 40;

    return Offset(
      width * 0.2 + column * 80 + offsetX,
      height * 0.1 + row * 160,
    );
  }

  //初始化关卡
  void loadLevel() {
    level0.bottles = copyBottles(levels[widget.currentLevel].bottles);
    selectedBottle = null;
    level0.steps.clear();
  }

  void clickBottle(int index) {
    if (level0.status != GameStatus.ready) {
      return;
    }

    if (selectedBottle == null) {
      selectedBottle = index;
      print("你选择了$index号瓶");
    } else if (selectedBottle == index) {
      selectedBottle = null;
    } else {
      if (level0.canPourToIndex(selectedBottle!, index)) {
        level0.status = GameStatus.moving;

        level0.animation.from = selectedBottle;
        level0.animation.to = index;

        //animationFrom = level0.animation!.from;
        //animationTo = index;

        movingPosition = Offset(
          getBottlePosition(index).dx - 65,
          getBottlePosition(index).dy - 50,
        );
      } else {
        print("不能倒水");
      }
    }
    setState(() {});
  }

  //撤销 根据step反推
  bool cancel() {
    if (level0.steps.isNotEmpty) {
      setState(() {
        ColorType color = level0.steps.last.color; //获取倒的颜色
        for (int i = 0; i < level0.steps.last.quantity; i++) {
          level0.bottles[level0.steps.last.from].colors.add(color); //给倒的瓶子加
          level0.bottles[level0.steps.last.to].colors.removeLast(); //给接的瓶子减
        }
        level0.steps.removeLast();
      });
      return true;
    }
    return false;
  }

  //重置动画
  void resetAnimation() {
    level0.status = GameStatus.ready;

    level0.animation.from = null;
    level0.animation.to = null;

    level0.animation.angle = 0;
    level0.animation.showWater = false;

    movingPosition = null;
  }

  //重置瓶子
  void restartGame() {
    setState(() {
      resetAnimation();
      level0.bottles = copyBottles(levels[widget.currentLevel].bottles);
      level0.steps.clear();
      selectedBottle = null;
    });
  }

  //重置水块
  void resetWaterState() {
    level0.waterStatus = WaterStatus.ready;
    moveWater = Water(0.0, 0.0);
    waterColumn = Water(0.0, 0.0);
    movedWater = Water(0.0, 0.0);
  }

  //关卡初始化
  @override
  void initState() {
    super.initState();
    loadLevel();
  }

  //当前状态
  void debugState() {
    print("""
    Bottle 瓶子
    status:${level0.status}
    from:${level0.animation.from}
    to:${level0.animation.to}
    showWater:${level0.animation.showWater}
    Water 颜料块
    status:${level0.waterStatus}
    """);
  }

  //当前位置信息
  void debugPositioned() {
    print("""
    Bottle 瓶子
    movePositioned:$movingPosition
    MoveWater 待移动的颜料
    width:${moveWater.width}
    height:${moveWater.height}
    position:${moveWater.positioned}
    WaterColumn 水柱
    width:${waterColumn.width}
    height:${waterColumn.height}
    position:${waterColumn.positioned}
    MovedWater 已移动的颜料
    width:${movedWater.width}
    height:${movedWater.height}
    position:${movedWater.positioned}
    """);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    width = size.width;
    height = size.height;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.pinkAccent,
        title: Text("关卡${widget.currentLevel + 1}"),
      ),
      body: Column(
        children: [
          Container(
            width: width,
            height: height * 0.8,
            color: Colors.grey,
            child: Stack(
              children: [
                ...List.generate(level0.bottles.length, (index) {
                  return AnimatedPositioned(
                    left:
                        index == level0.animation.from && movingPosition != null
                        ? movingPosition!.dx
                        : getBottlePosition(index).dx,
                    top:
                        index == level0.animation.from && movingPosition != null
                        ? movingPosition!.dy
                        : getBottlePosition(index).dy,

                    duration: Duration(milliseconds: 300),
                    onEnd: () {
                      if (!mounted) {
                        return;
                      }

                      if (level0.status == GameStatus.moving) {
                        level0.status = GameStatus.rotate;

                        setState(() {
                          level0.animation.angle = 0.08;
                        });

                        print("瓶子成功移动");
                      } else if (level0.status == GameStatus.returning) {
                        level0.status = GameStatus.ready;

                        level0.animation.from = null;
                        level0.animation.to = null;
                        movingPosition = null;

                        selectedBottle = null;
                        setState(() {});
                        print("瓶子成功返回");
                      }

                      debugState();
                      debugPositioned();
                    },

                    child: AnimatedRotation(
                      turns: index == level0.animation.from
                          ? level0.animation.angle
                          : 0.0,
                      duration: Duration(milliseconds: 300),
                      onEnd: () {
                        if (!mounted) {
                          return;
                        }

                        if (index != level0.animation.from) {
                          return;
                        }

                        if (level0.status == GameStatus.rotate) {
                          level0.status = GameStatus.pouring;

                          setState(() {
                            int quantity = level0.pourWaterQuantity(
                              level0.animation.from!,
                              level0.animation.to!,
                            );

                            level0.waterStatus = WaterStatus.ready;

                            waterHeight = (quantity == 0 ? 1 : quantity) * 26;

                            moveWater.width = 36;
                            moveWater.height = waterHeight;
                            moveWater.angle = 0.08;
                            moveWater.positioned = movingPosition!;

                            movedWater.width = 36;
                            movedWater.height = 0;
                            movedWater.positioned = getBottlePosition(
                              level0.animation.to!,
                            );

                            waterColumn.width = moveWater.height * 0.4;
                            waterColumn.height =
                                movedWater.positioned.dy -
                                moveWater.positioned.dy;
                            waterColumn.positioned = moveWater.positioned;

                            level0.animation.showWater = true;
                            //moveWater.height = 0.0;
                          });

                          pouringColor = level0
                              .bottles[level0.animation.from!]
                              .colors
                              .last;

                          Future.delayed(Duration(milliseconds: 50), () {
                            if (!mounted) return;

                            setState(() {
                              // level0.animation.waterPosition =
                              //     getBottlePosition(level0.animation.to!);
                              moveWater.height = 0.0;
                            });
                          });
                          print("瓶子成功旋转");
                        }
                        if (level0.status == GameStatus.recovery) {
                          level0.status = GameStatus.returning;
                          setState(() {
                            movingPosition = getBottlePosition(
                              level0.animation.from!,
                            );
                          });
                          print("瓶子成功回正");
                        }

                        debugState();
                        debugPositioned();
                      },
                      child: InkWell(
                        onTap: () {
                          clickBottle(index);
                          //setState(() {});
                        },

                        child: BottleWidget(
                          bottle: level0.bottles[index],
                          selected: selectedBottle == index,
                        ),
                      ),
                    ),
                  );
                }),
                if (level0.animation.showWater) ...[
                  //倒水瓶内水动画
                  AnimatedPositioned(
                    duration: Duration(milliseconds: 300),
                    left: moveWater.positioned.dx,
                    top: moveWater.positioned.dy,
                    child: AnimatedRotation(
                      turns: moveWater.angle,
                      duration: Duration(milliseconds: 300),
                      child: AnimatedContainer(
                        width: moveWater.width,
                        height: moveWater.height,
                        duration: Duration(milliseconds: 300),
                        child: PaintStreamWidget(
                          color: pouringColor!,
                          widgetHeight: moveWater.height,
                          widgetWidth: moveWater.width,
                        ),
                        onEnd: () {
                          if (!mounted) {
                            return;
                          }

                          if (level0.waterStatus != WaterStatus.ready) {
                            return;
                          }

                          level0.waterStatus = WaterStatus.flow;
                          setState(() {
                            waterColumn.width = 0;
                          });

                          print("颜料块成功消失");
                          debugState();
                          debugPositioned();
                        },
                      ),
                    ),
                  ),

                  //if (level0.waterStatus == WaterStatus.flow)
                  //水柱
                  AnimatedPositioned(
                    duration: Duration(milliseconds: 300),
                    left: waterColumn.positioned.dx,
                    top: waterColumn.positioned.dy,
                    child: AnimatedContainer(
                      width: waterColumn.width,
                      height: waterColumn.height,
                      duration: Duration(milliseconds: 300),
                      child: PaintStreamWidget(
                        color: pouringColor!,
                        widgetHeight: waterColumn.height,
                        widgetWidth: waterColumn.width,
                      ),
                      onEnd: () {
                        if (!mounted) {
                          return;
                        }

                        if (level0.waterStatus == WaterStatus.flow) {
                          level0.waterStatus = WaterStatus.done;
                          setState(() {
                            movedWater.height = waterHeight;
                          });
                        }
                        print("水流成功消失");
                        debugState();
                        debugPositioned();
                      },
                    ),
                  ),

                  //if (level0.waterStatus == WaterStatus.done)
                  //已经倒的水
                  AnimatedPositioned(
                    duration: Duration(milliseconds: 300),
                    left: movedWater.positioned.dx,
                    top: movedWater.positioned.dy,
                    child: AnimatedContainer(
                      width: movedWater.width,
                      height: movedWater.height,
                      duration: Duration(milliseconds: 300),
                      child: PaintStreamWidget(
                        color: pouringColor!,
                        widgetHeight: movedWater.height,
                        widgetWidth: movedWater.width,
                      ),
                      onEnd: () {
                        if (!mounted) {
                          return;
                        }

                        if (level0.status != GameStatus.pouring) {
                          return;
                        }

                        if (level0.waterStatus != WaterStatus.done) {
                          return;
                        }

                        level0.status = GameStatus.recovery;

                        int quantity = level0.pouringWater(
                          level0.animation.from!,
                          level0.animation.to!,
                        );
                        level0.steps.add(
                          Step(
                            level0.animation.from!,
                            level0.animation.to!,
                            quantity,
                            level0.bottles[level0.animation.to!].colors.last,
                          ),
                        );
                        setState(() {
                          level0.animation.angle = 0.0;
                          level0.animation.showWater = false;
                        });

                        print("颜料块成功移动");
                        debugState();
                        debugPositioned();
                        resetWaterState();
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: Container(
              color: Colors.pinkAccent,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      restartGame();
                    },
                    child: Text("重置"),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (cancel()) {
                        print("撤销成功");
                      } else {
                        print("撤销失败");
                      }
                    },
                    child: Text("撤销"),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
