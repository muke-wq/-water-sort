import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:game/game/game_controller.dart';
import 'package:game/game/game_status.dart';
import 'package:game/models/BFS.dart';
import 'package:game/models/bottle.dart';
import 'package:game/models/data.dart';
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
  //final int currentLevel;
  //final List<Bottle> bottles;
  final Level level;
  const InGameInterface({super.key, required this.level});

  @override
  State<InGameInterface> createState() => _InGameInterface();
}

class _InGameInterface extends State<InGameInterface> {
  late Level level;
  GameController nowLevel = GameController(bottles: []);

  int? selectedBottle; //选择瓶子的下标

  Offset? movingPosition; //移动的位置

  double width = 0.0;
  double height = 0.0;

  ///倒水时的水柱
  Water waterColumnOne = Water(0.0, 0.0);

  Water waterColumnTwo = Water(0.0, 0.0);

  ///动画瓶
  ///- 移动瓶
  AnimatedBottle? from;

  ///动画瓶
  ///- 接收瓶
  AnimatedBottle? to;

  bool isAutoPlaying = false;

  ///动画版本号
  int animationGeneration = 0;

  ///debug输出
  bool debugOutput = false;

  ///胜利判断
  bool isWin = false;

  ///是否处于播放状态
  bool play = false;
  bool playNext = true;

  ///播放的步数
  Queue<Move> autoMoves = Queue<Move>();

  ///瓶子[index]在整个画布中的位置
  ///
  ///[index]：瓶子的下标
  Offset getBottlePosition(int index) {
    int column = index % 4; //
    int row = index ~/ 4;

    double offsetX = row % 2 == 0 ? 0 : 40;

    return Offset(
      width * 0.2 + column * 80 + offsetX,
      height * 0.1 + row * 160,
    );
  }

  ///计算瓶子[index]内的颜料块位置 (未使用)
  ///
  ///- [bottleIndex]：瓶子的下标
  ///- [waterHeight]：指定液体的高度
  ///- [quantity]：液体数量
  Offset getWaterPosition(int bottleIndex, int waterHeight, int quantity) {
    final Offset bottle = getBottlePosition(bottleIndex);

    return Offset(
      bottle.dx + 4,
      bottle.dy + 4 + (4 - quantity - waterHeight) * bottleWaterHeight,
    );
  }

  /// 获取瓶子[index]的瓶口位置 (未使用)
  ///
  /// [index]：瓶子的下标
  Offset getBottleMouthPosition(int index) {
    final bottlePos = getBottlePosition(index);

    return Offset(
      bottlePos.dx + OffsetConfig.mouthOffsetX,
      bottlePos.dy + OffsetConfig.mouthOffsetY,
    );
  }

  ///初始化动画瓶子
  ///
  ///初始化分身瓶子动画状态
  ///
  ///- [fromIndex]：为要设为移动瓶的下标
  ///- [toIndex]：为要设为目标瓶的下标
  void initializeTheAnimatedBottle(int fromIndex, int toIndex) {
    nowLevel.status = GameStatus.moving;

    from = AnimatedBottle(
      bottle: nowLevel.bottles[fromIndex].copy(),
      position: getBottlePosition(fromIndex) - Offset(0, 15),
    );

    to = AnimatedBottle(
      bottle: nowLevel.bottles[toIndex].copy(),
      position: getBottlePosition(toIndex),
    );

    from!.moveColor = from!.bottle.colors.last;
    to!.moveColor = from!.bottle.colors.last;

    from!.moveWater = nowLevel.pourWaterQuantity(fromIndex, toIndex);
    to!.moveWater = from!.moveWater;

    from!.moveWaterHeight = from!.moveWater! * bottleWaterHeight;
    to!.moveWaterHeight = 0.0;

    from!.moveBottomIndex = from!.bottle.colors.length - from!.moveWater!;
    to!.moveBottomIndex = to!.bottle.colors.length;
  }

  ///瓶子点击事件
  ///
  ///- 点击未选中的瓶子：选中该瓶子
  ///- 点击当前选中的瓶子：取消选中
  ///- 点击其他瓶子：尝试执行倒水
  ///
  ///[index]：当前点击的瓶子下标
  ///
  Future<void> clickBottle(int index) async {
    if (nowLevel.status != GameStatus.ready) {
      print('[点击瓶子] 提前返回，status=${nowLevel.status}');
      return;
    }

    if (selectedBottle == null) {
      selectedBottle = index;
      if (debugOutput) print("你选择了$index号瓶");
    } else if (selectedBottle == index) {
      selectedBottle = null;
    } else {
      if (nowLevel.canPourToIndex(selectedBottle!, index)) {
        nowLevel.status = GameStatus.moving;

        nowLevel.animation.from = selectedBottle;
        nowLevel.animation.to = index;

        ///给动画瓶子初始化属性
        initializeTheAnimatedBottle(selectedBottle!, index);

        ///设置水柱坐标

        ///此处坐标为相对坐标 以from瓶子右下角为基准 offset( 边框 + 边距 , [from]待移动的颜料底部 + 边框 +边距 )
        waterColumnOne.positioned = Offset(
          4,
          from!.moveBottomIndex! * bottleWaterHeight + 4,
        );

        /// offset(+4 , -40)
        waterColumnTwo.positioned = Offset(
          to!.position.dx + 4,
          to!.position.dy - 40,
        );

        ///设置水柱宽度
        ///宽度默认为颜料块宽度的一半
        waterColumnOne.width = bottleWaterWidth / 2 - 5;
        waterColumnTwo.width = bottleWaterWidth / 2 - 10;

        ///设置水柱长度
        ///瓶口多出部分 + 动画颜料块的高度
        // waterColumnOne.height =
        //     14 + (Bottle.capacity - from!.moveBottomIndex!) * bottleWaterHeight;
        // waterColumnTwo.height =
        //     44 +
        //     (Bottle.capacity - to!.bottle.colors.length) * bottleWaterHeight;

        waterColumnOne.height = 0;
        waterColumnTwo.height = 0;

        //initializeTheAnimatedBottle(selectedBottle!);

        ///把要进行动画的颜料位置让出来
        for (int i = 0; i < from!.moveWater!; i++) {
          from!.bottle.colors.removeLast();
        }

        ///将原瓶透明化
        nowLevel.bottles[nowLevel.animation.from!].transparent = true;
        nowLevel.bottles[nowLevel.animation.to!].transparent = true;

        ///获取动画瓶移动位置
        final target = getBottlePosition(index);
        movingPosition = Offset(target.dx - 83, target.dy - 80);

        ///给第一次渲染时间
        final int id = animationGeneration;

        // 让 Flutter 有机会先构建更新后的界面
        if (mounted) {
          setState(() {});
        }

        await WidgetsBinding.instance.endOfFrame;

        if (!mounted || id != animationGeneration) {
          print(
            '[点击瓶子] 动画启动前返回，'
            'id=$id，generation=$animationGeneration',
          );
          return;
        }

        await playPourAnimation();

        if (debugOutput) {
          print("把${nowLevel.animation.from}倒进${nowLevel.animation.to}");
          debugState();
          debugAnimationBottle();
          debugWaterColumn();
        }
      } else {
        print("不能倒水");
      }
    }
    setState(() {});
  }

  ///撤销操作
  ///
  bool cancel() {
    if (nowLevel.steps.isNotEmpty) {
      setState(() {
        ColorType color = nowLevel.steps.last.color; //获取倒的颜色
        for (int i = 0; i < nowLevel.steps.last.quantity; i++) {
          nowLevel.bottles[nowLevel.steps.last.from].colors.add(color); //给倒的瓶子加
          nowLevel.bottles[nowLevel.steps.last.to].colors.removeLast(); //给接的瓶子减
        }
        nowLevel.steps.removeLast();
      });
      return true;
    }
    return false;
  }

  ///重置动画
  void resetAnimation() {
    nowLevel.status = GameStatus.ready;
    nowLevel.waterStatus = WaterStatus.ready;

    nowLevel.animation.from = null;
    nowLevel.animation.to = null;

    from = null;
    to = null;

    waterColumnOne = Water(0, 0);
    waterColumnTwo = Water(0, 0);

    movingPosition = null;
  }

  ///重置瓶子
  void restartGame() {
    setState(() {
      resetAnimation();
      nowLevel.bottles = copyBottles(level.bottles);
      selectedBottle = null;
      nowLevel.steps.clear();
      animationGeneration++;
    });
  }

  // ///
  // bool playStep(Move move) {
  //   selectedBottle = move.from;
  //   clickBottle(move.to);
  //   return true;
  // }

  // ///
  // bool playSteps() {
  //   return true;
  // }

  ///关卡初始化
  @override
  void initState() {
    super.initState();
    resetAnimation();
    level = widget.level.copy();
    nowLevel.bottles = copyBottles(widget.level.bottles);
    selectedBottle = null;
    nowLevel.steps.clear();

    //nowLevel.runBFS();
  }

  ///当前状态
  void debugState() {
    print("""

    Bottle 瓶子
    status:${nowLevel.status}
    from:${nowLevel.animation.from}
    to:${nowLevel.animation.to}

    Water 颜料块
    status:${nowLevel.waterStatus}
    """);
  }

  ////动画瓶子信息
  void debugAnimationBottle() {
    if (from == null || to == null) {
      print("动画瓶子已经被清理");
      return;
    }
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

  Future<void> playPourAnimation() async {
    animationGeneration++;
    final int id = animationGeneration;

    /// moving 将动画瓶子移至倒水点
    setState(() {
      from!.position = movingPosition!;
    });

    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted || id != animationGeneration) {
      print(
        '[动画中断] mounted=$mounted，'
        '动画id=$id，当前generation=$animationGeneration',
      );
      return;
    }

    /// rotate 将动画瓶子旋转至指定角度
    setState(() {
      nowLevel.status = GameStatus.rotate;
      from!.angle = 0.20;
    });

    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted || id != animationGeneration) {
      print(
        '[动画中断] mounted=$mounted，'
        '动画id=$id，当前generation=$animationGeneration',
      );
      return;
    }

    /// pouring 倒水
    ///   flow 倒水瓶开始减少
    setState(() {
      nowLevel.status = GameStatus.pouring;
      nowLevel.waterStatus = WaterStatus.flow;
      from!.moveWaterHeight = 0;
    });

    await Future.delayed(const Duration(milliseconds: 5));
    if (!mounted || id != animationGeneration) {
      print(
        '[动画中断] mounted=$mounted，'
        '动画id=$id，当前generation=$animationGeneration',
      );
      return;
    }

    /// pouring 倒水
    ///   flow 第一段水柱变长
    setState(() {
      waterColumnOne.height =
          20 + (Bottle.capacity - from!.moveBottomIndex!) * bottleWaterHeight;
    });

    await Future.delayed(const Duration(milliseconds: 150));
    if (!mounted || id != animationGeneration) {
      print(
        '[动画中断] mounted=$mounted，'
        '动画id=$id，当前generation=$animationGeneration',
      );
      return;
    }

    /// pouring 倒水
    ///   flow 第二段水柱变长
    setState(() {
      waterColumnTwo.height =
          44 + (Bottle.capacity - to!.bottle.colors.length) * bottleWaterHeight;
    });

    await Future.delayed(const Duration(milliseconds: 150));
    if (!mounted || id != animationGeneration) {
      print(
        '[动画中断] mounted=$mounted，'
        '动画id=$id，当前generation=$animationGeneration',
      );
      return;
    }

    /// pouring 倒水
    ///   flow 接收瓶开始增加
    setState(() {
      to!.moveWaterHeight = to!.moveWater! * bottleWaterHeight;
    });

    await Future.delayed(const Duration(milliseconds: 200));
    if (!mounted || id != animationGeneration) {
      print(
        '[动画中断] mounted=$mounted，'
        '动画id=$id，当前generation=$animationGeneration',
      );
      return;
    }

    /// pouring 倒水
    ///   done 水柱结束
    setState(() {
      nowLevel.waterStatus = WaterStatus.done;
      waterColumnOne.width = 0;
      waterColumnTwo.width = 0;
    });

    /// pouring 倒水
    ///   done 水动画结束
    // setState(() {
    //   // 隐藏水柱
    // });

    await Future.delayed(const Duration(milliseconds: 150));
    if (!mounted || id != animationGeneration) {
      print(
        '[动画中断] mounted=$mounted，'
        '动画id=$id，当前generation=$animationGeneration',
      );
      return;
    }

    /// recovery 瓶子回正
    setState(() {
      nowLevel.status = GameStatus.recovery;
      from!.angle = 0.0;
    });

    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted || id != animationGeneration) {
      print(
        '[动画中断] mounted=$mounted，'
        '动画id=$id，当前generation=$animationGeneration',
      );
      return;
    }

    /// returning 瓶子归位
    setState(() {
      nowLevel.status = GameStatus.returning;
      from!.position =
          getBottlePosition(nowLevel.animation.from!) - Offset(0, 15);
    });

    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted || id != animationGeneration) {
      print(
        '[动画中断] mounted=$mounted，'
        '动画id=$id，当前generation=$animationGeneration',
      );
      return;
    }

    /// 真正倒水
    int quantity = nowLevel.pouringWater(
      nowLevel.animation.from!,
      nowLevel.animation.to!,
    );
    nowLevel.steps.add(
      game.Step(
        nowLevel.animation.from!,
        nowLevel.animation.to!,
        quantity,
        from!.moveColor!,
      ),
    );

    /// ready 回到等待状态
    setState(() {
      nowLevel.bottles[nowLevel.animation.from!].transparent = false;
      nowLevel.bottles[nowLevel.animation.to!].transparent = false;
      resetAnimation();
    });

    ///判断胜利
    if (nowLevel.isWin()) {
      setState(() {
        selectedBottle = null;
      });

      ///等待瓶子恢复取消选中状态
      Future.delayed(Duration(milliseconds: 100), () {
        setState(() {
          LevelManager.isCompleted(level.id - 1);
          isWin = true;
        });
      });
      print("恭喜通关");
    }
  }

  Future<void> playAutoMoves() async {
    if (isAutoPlaying) {
      print('[自动播放] 已在播放，忽略重复启动');
      return;
    }

    isAutoPlaying = true;

    try {
      while (autoMoves.isNotEmpty && mounted) {
        final move = autoMoves.removeFirst();
        print('[自动播放] 开始 ${move.from} -> ${move.to}');

        selectedBottle = move.from;
        await clickBottle(move.to);

        await WidgetsBinding.instance.endOfFrame;

        print(
          '[自动播放] 返回 status=${nowLevel.status}，'
          '剩余=${autoMoves.length}',
        );
      }
    } finally {
      isAutoPlaying = false;
      print('[自动播放] 播放循环结束');
    }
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
        title: Text("关卡${level.id}"),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Container(
                width: width,
                height: height * 0.8,
                color: Colors.grey,
                child: Stack(
                  children: [
                    ...List.generate(nowLevel.bottles.length, (index) {
                      return Positioned(
                        left: getBottlePosition(index).dx,
                        top: getBottlePosition(index).dy,
                        child: InkWell(
                          onTap: () {
                            clickBottle(index);
                          },

                          child: BottleWidget(
                            bottle: nowLevel.bottles[index],
                            selected: selectedBottle == index,
                          ),
                        ),
                      );
                    }),

                    if (nowLevel.status != GameStatus.ready) ...[
                      if (debugOutput) ...[
                        debugPoint(from!.position, Colors.black),
                        debugPoint(
                          waterColumnTwo.positioned,
                          Colors.deepOrangeAccent,
                        ),
                        debugPoint(to!.position, Colors.blueAccent),
                      ],

                      ///动画瓶 -移动瓶子
                      AnimatedPositioned(
                        left: from!.position.dx,
                        top: from!.position.dy,
                        duration: Duration(milliseconds: 300),
                        onEnd: () {
                          if (!mounted) {
                            return;
                          }

                          if (debugOutput) {
                            print("瓶子发生移动!");
                            debugState();
                            debugAnimationBottle();
                            debugWaterColumn();
                          }
                        },
                        child: AnimatedRotation(
                          turns: from!.angle,
                          duration: Duration(milliseconds: 300),
                          onEnd: () {
                            if (!mounted) {
                              return;
                            }

                            if (debugOutput) {
                              print("瓶子成功旋转");
                              debugState();
                              debugAnimationBottle();
                              debugWaterColumn();
                            }
                          },
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                padding: EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    width: 2,
                                    color: Colors.black,
                                  ),
                                ),
                                width: bottleWaterWidth,
                                height: 120,
                                child: Stack(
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
                                            from!.moveWater! *
                                            bottleWaterHeight,
                                        child: Align(
                                          alignment:
                                              AlignmentGeometry.bottomCenter,
                                          child: AnimatedContainer(
                                            duration: Duration(
                                              milliseconds: 300,
                                            ),
                                            width: bottleWaterWidth,
                                            height: from!.moveWaterHeight,
                                            color: typeToColor(
                                              from!.moveColor!,
                                            ),
                                            onEnd: () {
                                              if (!mounted) {
                                                return;
                                              }

                                              if (debugOutput) {
                                                print("移动瓶内液体消失!");
                                                debugState();
                                                debugAnimationBottle();
                                                debugWaterColumn();
                                              }
                                            },
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Positioned(
                                right: waterColumnOne.positioned.dx,
                                bottom: waterColumnOne.positioned.dy,
                                child: AnimatedContainer(
                                  decoration: BoxDecoration(
                                    color: typeToColor(from!.moveColor!),
                                    borderRadius: BorderRadiusGeometry.only(
                                      topLeft: Radius.circular(5),
                                      topRight: Radius.circular(5),
                                    ),
                                  ),
                                  width: waterColumnOne.width,
                                  height: waterColumnOne.height,
                                  duration: Duration(milliseconds: 150),
                                  onEnd: () {
                                    if (!mounted) {
                                      return;
                                    }

                                    if (debugOutput) {
                                      print("第一段水柱发生变化!");
                                      debugState();
                                      debugAnimationBottle();
                                      debugWaterColumn();
                                    }
                                  },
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
                              children: [
                                ...to!.bottle.colors.asMap().entries.map((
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
                                      to!.moveBottomIndex! * bottleWaterHeight,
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

                                          if (debugOutput) {
                                            print("倒水动画完成,瓶子开始回正!");
                                            debugState();
                                            debugAnimationBottle();
                                            debugWaterColumn();
                                          }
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

                      ///Colors.green
                      ///水柱
                      Positioned(
                        left: waterColumnTwo.positioned.dx,
                        top: waterColumnTwo.positioned.dy,
                        child: AnimatedContainer(
                          decoration: BoxDecoration(
                            color: typeToColor(from!.moveColor!),
                            borderRadius: BorderRadiusGeometry.only(
                              topLeft: Radius.circular(5),
                              topRight: Radius.circular(5),
                            ),
                          ),
                          width: waterColumnTwo.width,
                          height: waterColumnTwo.height,
                          duration: Duration(milliseconds: 150),
                          onEnd: () {
                            if (!mounted) {
                              return;
                            }

                            if (debugOutput) {
                              print("第二段水柱发生变化!");
                              debugState();
                              debugAnimationBottle();
                              debugWaterColumn();
                            }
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
                        onPressed: nowLevel.status == GameStatus.ready
                            ? () {
                                if (cancel()) print("撤销成功");
                              }
                            : null,
                        child: Text("撤销"),
                      ),
                      ElevatedButton(
                        onPressed: nowLevel.status == GameStatus.ready
                            ? () {
                                nowLevel.runBFS(debugOutput);
                              }
                            : null,
                        child: Text("提示"),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          autoMoves = Queue<Move>.from(
                            nowLevel.runBFS(debugOutput),
                          );
                          playAutoMoves();
                        },
                        child: Text("播放"),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (isWin)
            Positioned.fill(
              child: Container(
                color: Colors.black54,
                child: Center(
                  child: Container(
                    width: 250,
                    height: 180,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Text("恭喜通关,用了${nowLevel.usedSteps()}步"),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            if (LevelManager.unlockLevels(level.id))
                              ElevatedButton(
                                onPressed: () {
                                  setState(() {
                                    level = LevelManager.levels[level.id];
                                    restartGame();
                                    animationGeneration = 0;
                                    isWin = false;
                                  });
                                },
                                child: Text("下一关"),
                              ),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: Text("菜  单"),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
