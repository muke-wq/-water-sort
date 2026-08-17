import 'package:flutter/material.dart';
import 'package:game/game/game_controller.dart';
import 'package:game/game/game_status.dart';
import 'package:game/models/bottle.dart';
import 'package:game/models/level.dart';
import 'package:game/widgets/bottle_widget.dart';
import 'package:game/widgets/debugPoint_widget.dart';
import 'package:game/widgets/paint_stream_widget.dart';
import 'package:game/models/step.dart' as game;

///动画瓶子类
///
///- [bottle]瓶子类
///- [position]瓶子左上角坐标
///- [angle]瓶子旋转角度
///
///- [moveColor]参与动画的颜料块颜色
///- [moveWater]参与动画的颜料块数量
///- [moveWaterHeight]参与动画的颜料块高度
///- [moveBottomIndex]参与动画颜料块最下方颜料块的下标
class AnimatedBottle {
  Bottle bottle;
  Offset position;
  double angle;
  ColorType? moveColor;
  int? moveWater;
  double? moveWaterHeight;
  int? moveBottomIndex;
  AnimatedBottle({
    required this.bottle,
    this.position = Offset.zero,
    this.angle = 0.0,
  });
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

  ///水块高度
  double waterHeight = 0.0;

  ///在瓶内要移动的水
  //Water moveWater = Water(0.0, 0.0);

  ///倒水时的水柱
  Water waterColumnOne = Water(0.0, 0.0);

  Water waterColumnTwo = Water(0.0, 0.0);

  ///已完成移动的水
  //Water movedWater = Water(0.0, 0.0);

  ///动画瓶子颜色数据
  Bottle? animatedBottle;

  ///动画瓶子位置
  Offset? animatedBottlePosition;

  ///动画瓶
  ///- 移动瓶
  AnimatedBottle? from;

  ///动画瓶
  ///- 接收瓶
  AnimatedBottle? to;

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

  ///初始化关卡
  void loadLevel() {
    level0.bottles = copyBottles(levels[widget.currentLevel].bottles);
    selectedBottle = null;
    level0.steps.clear();
  }

  ///初始化动画瓶子
  ///
  ///初始化分身瓶子动画状态
  ///
  ///[index]为要复制瓶子的下标
  void initializeTheAnimatedBottle(int index) {
    level0.status = GameStatus.moving;

    setState(() {
      animatedBottle = level0.bottles[level0.animation.from!].copy();
      animatedBottlePosition = getBottlePosition(index);
    });
    //debugAnimationBottle();
  }

  ///瓶子点击事件
  ///
  ///- 点击未选中的瓶子：选中该瓶子
  ///- 点击当前选中的瓶子：取消选中
  ///- 点击其他瓶子：尝试执行倒水
  ///
  ///[index]当前点击的瓶子下标
  ///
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

        ///给动画瓶子初始化属性
        from = AnimatedBottle(
          bottle: level0.bottles[selectedBottle!].copy(),
          position: getBottlePosition(selectedBottle!) - Offset(0, 15),
        );

        to = AnimatedBottle(
          bottle: level0.bottles[index].copy(),
          position: getBottlePosition(index),
        );

        from!.moveColor = from!.bottle.colors.last;
        to!.moveColor = from!.bottle.colors.last;

        from!.moveWater = level0.pourWaterQuantity(selectedBottle!, index);
        to!.moveWater = from!.moveWater;

        from!.moveWaterHeight = from!.moveWater! * bottleWaterHeight;
        to!.moveWaterHeight = 0.0;

        from!.moveBottomIndex = from!.bottle.colors.length - from!.moveWater!;
        to!.moveBottomIndex = to!.bottle.colors.length;

        ///设置水柱坐标

        ///此处坐标为相对坐标 以from瓶子右下角为基准 offset( 边框 + 边距 , [from]待移动的颜料底部 + 边框 +边距 )
        waterColumnOne.positioned = Offset(
          4,
          from!.moveBottomIndex! * bottleWaterHeight + 4,
        );

        waterColumnTwo.positioned = Offset(
          to!.position.dx + 4,
          to!.position.dy - 40,
        );

        ///设置水柱宽度
        ///宽度默认为颜料块宽度的一半
        waterColumnOne.width = 0;
        waterColumnTwo.width = 0;

        ///设置水柱长度
        ///瓶口多出部分 + 动画颜料块的高度
        ///
        ///
        waterColumnOne.height =
            14 + (Bottle.capacity - from!.moveBottomIndex!) * bottleWaterHeight;
        waterColumnTwo.height =
            44 +
            (Bottle.capacity - to!.bottle.colors.length) * bottleWaterHeight;

        //initializeTheAnimatedBottle(selectedBottle!);

        ///把要进行动画的颜料位置让出来
        for (int i = 0; i < from!.moveWater!; i++) {
          from!.bottle.colors.removeLast();
        }

        ///将原瓶透明化
        level0.bottles[level0.animation.from!].transparent = true;
        level0.bottles[level0.animation.to!].transparent = true;

        ///取消选中F
        //selectedBottle = null;F

        final target = getBottlePosition(index);

        movingPosition = Offset(target.dx - 83, target.dy - 80);

        Future.delayed(Duration(milliseconds: 50), () {
          if (!mounted) return;
          setState(() {
            from!.position = movingPosition!;
          });
        });

        print("把${level0.animation.from}倒进${level0.animation.to}");

        debugAnimationBottle();
        debugWaterColumn();
      } else {
        print("不能倒水");
      }
    }
    setState(() {});
  }

  ///撤销操作
  ///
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

  ///重置动画
  void resetAnimation() {
    level0.status = GameStatus.ready;

    level0.animation.from = null;
    level0.animation.to = null;

    level0.animation.angle = 0;
    level0.animation.showWater = false;

    movingPosition = null;
  }

  ///重置瓶子
  void restartGame() {
    setState(() {
      resetAnimation();
      level0.bottles = copyBottles(levels[widget.currentLevel].bottles);
      level0.steps.clear();
      selectedBottle = null;
    });
  }

  ///重置水块
  void resetWaterState() {
    level0.waterStatus = WaterStatus.ready;
    //moveWater = Water(0.0, 0.0);
    waterColumnTwo = Water(0.0, 0.0);
    //movedWater = Water(0.0, 0.0);
  }

  ///关卡初始化
  @override
  void initState() {
    super.initState();
    loadLevel();
  }

  ///当前状态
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

  ////动画瓶子信息
  void debugAnimationBottle() {
    print("""
    From 动画瓶子
    Angle:${from!.angle}
    Position:${from!.position}
    MoveBottomIndex:${from!.moveBottomIndex}
    MoveColor:${from!.moveColor}
    moveWater:${from!.moveWater}
    MoveWaterHeight:${from!.moveWaterHeight}

    To 动画瓶子
    Position:${to!.position}
    MoveBottomIndex:${to!.moveBottomIndex}
    MoveColor:${to!.moveColor}
    moveWater:${to!.moveWater}
    MoveWaterHeight:${to!.moveWaterHeight}
    """);
  }

  ///动画水柱信息
  void debugWaterColumn() {
    print("""

    One 第一段水柱
    Position:
      Right:${waterColumnOne.positioned.dx}
      Bottom:${waterColumnOne.positioned.dy}
    Width:${waterColumnOne.width}
    Height:${waterColumnOne.height}

    Two 第二段水柱
    Position:
      Left:${waterColumnTwo.positioned.dx}
      Top:${waterColumnTwo.positioned.dy}
    Width:${waterColumnTwo.width}
    Height:${waterColumnTwo.height}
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
                  return Positioned(
                    left: getBottlePosition(index).dx,
                    top: getBottlePosition(index).dy,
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
                  );
                }),

                if (level0.status != GameStatus.ready) ...[
                  debugPoint(from!.position, Colors.black),
                  debugPoint(
                    waterColumnTwo.positioned,
                    Colors.deepOrangeAccent,
                  ),
                  debugPoint(to!.position, Colors.blueAccent),

                  ///动画瓶 -移动瓶子
                  AnimatedPositioned(
                    left: from!.position.dx,
                    top: from!.position.dy,
                    duration: Duration(milliseconds: 300),
                    onEnd: () {
                      if (!mounted) {
                        return;
                      }

                      if (level0.status == GameStatus.moving) {
                        level0.status = GameStatus.rotate;

                        setState(() {
                          from!.angle = 0.20;
                        });

                        print("瓶子成功移动,开始旋转");
                      } else if (level0.status == GameStatus.returning) {
                        level0.status = GameStatus.ready;

                        ///真正移动水
                        int quantity = level0.pouringWater(
                          level0.animation.from!,
                          level0.animation.to!,
                        );
                        level0.steps.add(
                          game.Step(
                            level0.animation.from!,
                            level0.animation.to!,
                            quantity,
                            from!.moveColor!,
                          ),
                        );

                        level0.bottles[level0.animation.from!].transparent =
                            false;
                        level0.bottles[level0.animation.to!].transparent =
                            false;

                        level0.animation.from = null;
                        level0.animation.to = null;
                        movingPosition = null;

                        //selectedBottle = null;
                        setState(() {});
                        print("瓶子成功返回,回到等待状态");
                      }

                      debugState();
                      //debugPositioned();
                      debugAnimationBottle();
                      debugWaterColumn();
                    },

                    child: AnimatedRotation(
                      turns: from!.angle,
                      duration: Duration(milliseconds: 300),
                      onEnd: () {
                        if (!mounted) {
                          return;
                        }

                        if (level0.status == GameStatus.rotate) {
                          level0.status = GameStatus.pouring;

                          setState(() {
                            from!.moveWaterHeight = 0.0;
                            waterColumnOne.width = bottleWaterWidth / 2;
                          });

                          print("瓶子成功旋转,开始倒水");
                        }
                        if (level0.status == GameStatus.recovery) {
                          level0.status = GameStatus.returning;
                          setState(() {
                            from!.position =
                                getBottlePosition(level0.animation.from!) -
                                Offset(0, 15);
                          });
                          print("瓶子成功回正,开始返回");
                        }

                        debugState();
                        debugAnimationBottle();
                        debugWaterColumn();
                        //debugPositioned();
                      },
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            padding: EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              border: Border.all(width: 2, color: Colors.black),
                            ),
                            width: bottleWaterWidth,
                            height: 120,
                            child: Stack(
                              //alignment: AlignmentGeometry.bottomCenter,
                              children: [
                                ...from!.bottle.colors.asMap().entries.map((
                                  entry,
                                ) {
                                  final index = entry.key;
                                  final color = entry.value;
                                  return Positioned(
                                    bottom: index * bottleWaterHeight,
                                    child: Container(
                                      width: bottleWaterWidth,
                                      height: bottleWaterHeight,
                                      color: typeToColor(color),
                                    ),
                                  );
                                }),
                                Positioned(
                                  bottom:
                                      from!.moveBottomIndex! *
                                      bottleWaterHeight,
                                  child: SizedBox(
                                    width: bottleWaterWidth,
                                    height:
                                        from!.moveWater! * bottleWaterHeight,
                                    child: Align(
                                      alignment: AlignmentGeometry.bottomCenter,
                                      child: AnimatedContainer(
                                        duration: Duration(milliseconds: 500),
                                        width: bottleWaterWidth,
                                        height: from!.moveWaterHeight,
                                        color: typeToColor(from!.moveColor!),
                                        onEnd: () {
                                          if (!mounted) {
                                            return;
                                          }

                                          // if (level0.waterStatus ==
                                          //     WaterStatus.ready) {
                                          //   return;
                                          // }

                                          level0.waterStatus = WaterStatus.flow;
                                          setState(() {
                                            waterColumnOne.width = 0.0;
                                            to!.moveWaterHeight =
                                                to!.moveWater! *
                                                bottleWaterHeight;
                                          });

                                          print("颜料块成功消失,出现水柱");
                                          debugState();
                                          //debugPositioned();
                                          debugAnimationBottle();
                                          debugWaterColumn();
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          //if (level0.waterStatus == WaterStatus.flow)
                          //if(level0.status == GameStatus.pouring)
                            Positioned(
                              right: waterColumnOne.positioned.dx,
                              bottom: waterColumnOne.positioned.dy,
                              child: AnimatedContainer(
                                duration: Duration(milliseconds: 250),
                                width: waterColumnOne.width,
                                height: waterColumnOne.height,
                                color: typeToColor(from!.moveColor!),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  ///动画瓶 -接收瓶子
                  Positioned(
                    left: to!.position.dx,
                    top: to!.position.dy,
                    child: AnimatedRotation(
                      turns: to!.angle,
                      duration: Duration(milliseconds: 300),
                      child: Container(
                        padding: EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          border: Border.all(width: 2, color: Colors.black),
                        ),
                        width: bottleWaterWidth,
                        height: 120,
                        child: Stack(
                          //alignment: AlignmentGeometry.bottomCenter,
                          children: [
                            ...to!.bottle.colors.asMap().entries.map((entry) {
                              final index = entry.key;
                              final color = entry.value;
                              return Positioned(
                                bottom: index * bottleWaterHeight,
                                child: Container(
                                  width: bottleWaterWidth,
                                  height: bottleWaterHeight,
                                  color: typeToColor(color),
                                ),
                              );
                            }),
                            Positioned(
                              bottom: to!.moveBottomIndex! * bottleWaterHeight,
                              child: SizedBox(
                                width: bottleWaterWidth,
                                height: to!.moveWater! * bottleWaterHeight,
                                child: Align(
                                  alignment: AlignmentGeometry.bottomCenter,
                                  child: AnimatedContainer(
                                    duration: Duration(milliseconds: 300),
                                    width: bottleWaterWidth,
                                    height: to!.moveWaterHeight,
                                    color: typeToColor(to!.moveColor!),
                                    onEnd: () {
                                      if (!mounted) {
                                        return;
                                      }

                                      if (level0.waterStatus ==
                                          WaterStatus.ready) {
                                        return;
                                      }

                                      level0.status = GameStatus.recovery;
                                      level0.waterStatus = WaterStatus.done;
                                      setState(() {
                                        from!.angle = 0.0;
                                      });
                                      debugAnimationBottle();
                                      debugWaterColumn();
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  ///from!.moveColor!,
                  ///水柱
                  Positioned(
                    left: waterColumnTwo.positioned.dx,
                    top: waterColumnTwo.positioned.dy,
                    child: AnimatedContainer(
                      width: waterColumnTwo.width,
                      height: waterColumnTwo.height,
                      duration: Duration(milliseconds: 300),
                      child: PaintStreamWidget(
                        color: ColorType.green,
                        widgetHeight: waterColumnTwo.height,
                        widgetWidth: waterColumnTwo.width,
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
