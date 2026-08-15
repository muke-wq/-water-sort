import 'package:flutter/material.dart';
import 'package:game/game/game_controller.dart';
import 'package:game/game/game_status.dart';
import 'package:game/models/bottle.dart';
import 'package:game/models/level.dart';
import 'package:game/widgets/bottle_widget.dart';
import 'package:game/widgets/debugPoint_widget.dart';
import 'package:game/widgets/paint_stream_widget.dart';
import 'package:game/models/step.dart' as game;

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

  //计算瓶内颜料块位置
  Offset getWaterPosition(int bottleIndex, int waterHeight, int quantity) {
    final Offset bottle = getBottlePosition(bottleIndex);

    return Offset(
      bottle.dx + 4,
      bottle.dy + 4 + (4 - quantity - waterHeight) * bottleWaterHeight,
    );
  }

  Offset getBottleMouthPosition(int index) {
    final bottlePos = getBottlePosition(index);

    return Offset(
      bottlePos.dx + OffsetConfig.mouthOffsetX,
      bottlePos.dy + OffsetConfig.mouthOffsetY,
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

        final target = getBottlePosition(index);

        movingPosition = Offset(target.dx - 68, target.dy - 60);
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

                            waterHeight =
                                (quantity == 0 ? 1 : quantity) *
                                bottleWaterHeight;

                            moveWater.width = bottleWaterWidth;
                            moveWater.height = waterHeight;
                            moveWater.angle = 0.08;
                            moveWater.positioned = movingPosition!;
                            moveWater.bottom =
                                moveWater.positioned.dy + moveWater.height;

                            movedWater.width = bottleWaterWidth - 8;
                            movedWater.height = 0.0;
                            movedWater.positioned = getWaterPosition(
                              level0.animation.to!,
                              level0
                                  .bottles[level0.animation.to!]
                                  .colors
                                  .length,
                              quantity,
                            );
                            movedWater.bottom =
                                movedWater.positioned.dy + movedWater.height;

                            waterColumn.width = moveWater.height * 0.4;
                            waterColumn.height =
                                movedWater.positioned.dy -
                                movingPosition!.dy +
                                waterHeight +
                                2;
                            waterColumn.positioned = Offset(
                              moveWater.positioned.dx +
                                  (movedWater.positioned.dx -
                                      moveWater.positioned.dx),
                              movingPosition!.dy,
                            );

                            pouringColor = level0
                                .bottles[level0.animation.from!]
                                .colors
                                .last;
                            //先把水消掉看效果
                            for (int i = 0; i < quantity; i++) {
                              level0.bottles[level0.animation.from!].colors
                                  .removeLast();
                            }
                            level0.animation.showWater = true;
                            //moveWater.height = 0.0;
                          });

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
                  debugPoint(moveWater.positioned, Colors.black),
                  debugPoint(movingPosition!, Colors.deepOrangeAccent),
                  debugPoint(movedWater.positioned, Colors.blueAccent),
                  //倒水瓶内水动画
                  Positioned(
                    left: moveWater.positioned.dx,
                    top: moveWater.positioned.dy,
                    child: AnimatedRotation(
                      turns: moveWater.angle,
                      alignment: Alignment.center,
                      duration: Duration(milliseconds: 10000),
                      child: Container(
                        padding: EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          border: Border.all(
                            width: 4,
                            color: Colors.black,
                          ),
                        ),
                        width: moveWater.width,
                        height: 124,
                        child: Align(
                          alignment: AlignmentGeometry.bottomCenter,
                          child: SizedBox(
                            width: moveWater.width,
                            height: waterHeight,
                            child: Align(
                              alignment: AlignmentGeometry.bottomCenter,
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

                                  //level0.waterStatus = WaterStatus.flow;
                                  setState(() {
                                    //waterColumn.width = 0;
                                    //movedWater.height = waterHeight;
                                  });

                                  print("颜料块成功消失");
                                  debugState();
                                  debugPositioned();
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  if (level0.waterStatus == WaterStatus.flow)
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
                              //movedWater.height = waterHeight;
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
                    top:
                        movedWater.positioned.dy +
                        (waterHeight - movedWater.height),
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

                        // int quantity = level0.pouringWater(
                        //   level0.animation.from!,
                        //   level0.animation.to!,
                        // );
                        // level0.steps.add(
                        //   game.Step(
                        //     level0.animation.from!,
                        //     level0.animation.to!,
                        //     quantity,
                        //     level0.bottles[level0.animation.to!].colors.last,
                        //   ),
                        // );
                        // setState(() {
                        //   level0.animation.angle = 0.0;
                        //   level0.animation.showWater = false;
                        // });

                        print("颜料块成功移动");
                        debugState();
                        level0.animation.showWater = false;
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
