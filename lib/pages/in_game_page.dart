import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:game/game/game_controller.dart';
import 'package:game/game/game_status.dart';
import 'package:game/models/BFS.dart';
import 'package:game/models/bottle.dart';
import 'package:game/models/data.dart';
import 'package:game/models/level.dart';
import 'package:game/widgets/animatedBottle_widget.dart';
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
  Size size;
  double angle;
  ColorType moveColor;
  int moveWater;
  double moveWaterHeight;
  int moveBottomIndex;
  AnimatedBottle({
    required this.bottle,
    required this.position,
    required this.size,
    this.angle = 0.0,
    required this.moveColor,
    required this.moveWater,
    required this.moveWaterHeight,
    required this.moveBottomIndex,
  });
}

//游戏界面
class InGameInterface extends StatefulWidget {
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
  Water waterColumnOne = Water(width: 0.0, height: 0.0);

  Water waterColumnTwo = Water(width: 0.0, height: 0.0);

  ///动画瓶
  ///- 移动瓶
  AnimatedBottle? from;

  ///动画瓶
  ///- 接收瓶
  AnimatedBottle? to;

  //是否处于播放状态
  bool isAutoPlaying = false;

  ///动画版本号
  int animationGeneration = 0;

  ///状态版本
  int boardVersion = 0;

  ///自动播放任务版本
  int autoGeneration = 0;

  ///debug输出
  bool debugOutput = false;

  ///胜利判断
  bool isWin = false;

  ///播放的步数
  Queue<Move> autoMoves = Queue<Move>();

  ///提示选中的倒水瓶
  int? hintFrom;

  ///提示选中的接收瓶
  int? hintTo;

  ///是否在计算提示
  bool isSolvingHint = false;

  ///是否在计算提示
  bool isSolvingAuto = false;

  ///布局信息
  late BoardLayout layout;

  // 两段水柱的连接点
  Offset? waterJointPoint;

  //倒水瓶旋转中心
  Offset? debugBottleCenter;

  Offset? debugBottleSurface;

  ///计算瓶口位置
  Offset getRotatedBottlePoint({
    required Offset bottlePosition,
    required Size bottleSize,
    required Offset localPoint,
    required Size originalSize,
    required double angle,
  }) {
    // 计算缩放比例
    final scaleX = bottleSize.width / originalSize.width;
    final scaleY = bottleSize.height / originalSize.height;

    // 将原始局部坐标转换成实际尺寸
    final point = Offset(localPoint.dx * scaleX, localPoint.dy * scaleY);

    // 旋转中心
    final center = Offset(bottleSize.width / 2, bottleSize.height / 2);

    //
    debugBottleCenter = bottlePosition + center;

    // 相对于旋转中心的坐标
    final dx = point.dx - center.dx;
    final dy = point.dy - center.dy;

    // 旋转
    final rotated = Offset(
      dx * math.cos(angle) - dy * math.sin(angle),
      dx * math.sin(angle) + dy * math.cos(angle),
    );

    // 转换回棋盘全局坐标
    return bottlePosition + center + rotated;
  }

  void prepareWaterGeometry() {
    final targetScale = to!.size.height / 120;

    final localY =
        120 -
        (from!.moveBottomIndex * bottleWaterHeight + 4) -
        calculateFirstStreamHeight();

    waterJointPoint = getRotatedBottlePoint(
      bottlePosition: from!.position,
      bottleSize: from!.size,
      localPoint: Offset(32, localY),
      originalSize: const Size(40, 120),
      angle: from!.angle,
    );

    // 第二段从连接点开始
    waterColumnTwo.positioned = Offset(
      waterJointPoint!.dx - waterColumnTwo.width / 2,
      waterJointPoint!.dy,
    );

    // 接收瓶当前液面
    final surfaceY =
        to!.position.dy +
        (4 + (Bottle.capacity - to!.bottle.colors.length) * bottleWaterHeight) *
            targetScale;

    debugBottleSurface = Offset(waterJointPoint!.dx, surfaceY);

    waterColumnTwo.targetHeight = math.max(0, surfaceY - waterJointPoint!.dy);
  }

  //计算第一次水柱的高
  double calculateFirstStreamHeight() {
    final sourceScaleX = from!.size.width / 40;
    final sourceScaleY = from!.size.height / 120;

    final targetScale = to!.size.height / 120;

    // 第一段水柱的中心 X（原始瓶子坐标）
    const localX = 32.0;

    // 第二段水柱的宽度
    waterColumnTwo.width = (bottleWaterWidth / 2 - 10) * targetScale;

    // 保留你原来的水平偏移
    final targetX =
        to!.position.dx + 4 * targetScale + waterColumnTwo.width / 2;

    // 瓶子旋转中心
    final center = Offset(from!.size.width / 2, from!.size.height / 2);

    // 第一段水柱中心的实际 X
    final actualX = localX * sourceScaleX;

    final dx = actualX - center.dx;

    // 目标点相对于旋转中心的 X
    final targetDx = targetX - from!.position.dx - center.dx;

    final sinAngle = math.sin(from!.angle);

    if (sinAngle.abs() < 0.000001) {
      throw StateError('倒水瓶旋转角度不能为零');
    }

    // 反算旋转前的 Y 坐标
    final actualY =
        center.dy + (dx * math.cos(from!.angle) - targetDx) / sinAngle;

    final localY = actualY / sourceScaleY;

    // 第一段水柱原来的 bottom 定位
    final bottom = from!.moveBottomIndex * bottleWaterHeight + 4;

    return 120 - bottom - localY;
  }

  ///初始化动画瓶子
  ///
  ///初始化分身瓶子动画状态
  ///
  ///- [fromIndex]：为要设为移动瓶的下标
  ///- [toIndex]：为要设为目标瓶的下标
  void initializeTheAnimatedBottle(
    int fromIndex,
    int toIndex,
    BottlePlacement fromPlacement,
    BottlePlacement toPlacement,
  ) {
    nowLevel.status = GameStatus.moving;

    final fromBottle = nowLevel.bottles[fromIndex].copy();
    final fromMoveColor = fromBottle.colors.last;
    final fromMoveWater = nowLevel.pourWaterQuantity(fromIndex, toIndex);
    final fromMoveWaterHeight = fromMoveWater * bottleWaterHeight;
    final fromMoveBottomIndex = fromBottle.colors.length - fromMoveWater;

    from = AnimatedBottle(
      bottle: fromBottle,
      position: fromPlacement.position,
      size: fromPlacement.size,
      moveColor: fromMoveColor,
      moveWater: fromMoveWater,
      moveWaterHeight: fromMoveWaterHeight,
      moveBottomIndex: fromMoveBottomIndex,
    );

    final toBottle = nowLevel.bottles[toIndex].copy();
    final toMoveColor = fromBottle.colors.last;
    final toMoveWater = fromMoveWater;
    final toMoveWaterHeight = 0.0;
    final toMoveBottomIndex = toBottle.colors.length;

    to = AnimatedBottle(
      bottle: toBottle,
      position: toPlacement.position,
      size: toPlacement.size,
      moveColor: toMoveColor,
      moveWater: toMoveWater,
      moveWaterHeight: toMoveWaterHeight,
      moveBottomIndex: toMoveBottomIndex,
    );
  }

  ///初始化水柱
  void initializeWaterStreams() {
    final scale = to!.size.height / 120;

    waterColumnOne.positioned = Offset(
      4,
      from!.moveBottomIndex * bottleWaterHeight + 4,
    );

    /// offset(+4 , -40)
    waterColumnTwo.positioned = Offset(
      to!.position.dx + (4 * scale),
      to!.position.dy - (40 * scale),
    );

    ///设置水柱宽度
    ///宽度默认为颜料块宽度的0.2
    waterColumnOne.width = bottleWaterWidth * 0.2;
    waterColumnTwo.width = (bottleWaterWidth / 2 - 10) * scale;

    waterColumnOne.height = 0;
    waterColumnTwo.height = 0;
  }

  //判断动画版本
  // bool isAnimationCurrent(int id, int version) {
  //   return mounted && id == animationGeneration && version == boardVersion;
  // }

  bool isAnimationCurrent(int id, int version) {
    final valid =
        mounted && id == animationGeneration && version == boardVersion;

    if (!valid) {
      debugPrint(
        '[动画检查失败] '
        'mounted=$mounted, '
        'id=$id, '
        'animationGeneration=$animationGeneration, '
        'taskBoardVersion=$version, '
        'boardVersion=$boardVersion',
      );
    }

    return valid;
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
    if (!mounted || nowLevel.status != GameStatus.ready) {
      return;
    }

    // 清理提示
    setState(() {
      hintFrom = null;
      hintTo = null;
    });

    if (selectedBottle == null) {
      selectedBottle = index;
    } else if (selectedBottle == index) {
      selectedBottle = null;
    } else {
      //保存来源索引
      final fromIndex = selectedBottle!;

      if (nowLevel.canPourToIndex(fromIndex, index)) {
        boardVersion++;

        // 创建新的动画身份
        final id = ++animationGeneration;
        final version = boardVersion;

        nowLevel.status = GameStatus.moving;

        nowLevel.animation.from = fromIndex;
        nowLevel.animation.to = index;

        initializeTheAnimatedBottle(
          fromIndex,
          index,
          layout.getBottlePlacement(fromIndex),
          layout.getBottlePlacement(index),
        );

        final scale = to!.size.height / 120;

        initializeWaterStreams();

        for (int i = 0; i < from!.moveWater; i++) {
          from!.bottle.colors.removeLast();
        }

        nowLevel.bottles[fromIndex].transparent = true;
        nowLevel.bottles[index].transparent = true;

        final target = layout.getBottlePosition(index);

        movingPosition = Offset(
          target.dx - (bottleWaterWidth * 1.5 * scale),
          target.dy - (80 * scale),
        );

        if (mounted) {
          setState(() {});
        }

        // 等待首次渲染
        await WidgetsBinding.instance.endOfFrame;

        if (!isAnimationCurrent(id, version)) {
          return;
        }

        // 播放倒水动画
        await playPourAnimation(id: id, version: version);

        if (!isAnimationCurrent(id, version)) {
          return;
        }

        if (debugOutput) {
          debugState();
          debugAnimationBottle();
          debugWaterColumn();
        }
      } else {
        print("不能倒水");
      }
    }

    if (mounted) {
      setState(() {});
    }
  }

  ///撤销操作
  ///
  bool cancel() {
    if (nowLevel.status != GameStatus.ready || nowLevel.steps.isEmpty) {
      return false;
    }

    boardVersion++;

    setState(() {
      ColorType color = nowLevel.steps.last.color; //获取倒的颜色
      for (int i = 0; i < nowLevel.steps.last.quantity; i++) {
        nowLevel.bottles[nowLevel.steps.last.from].colors.add(color); //给倒的瓶子加
        nowLevel.bottles[nowLevel.steps.last.to].colors.removeLast(); //给接的瓶子减
      }
      nowLevel.steps.removeLast();

      hintFrom = null;
      hintTo = null;
    });
    return true;
  }

  ///重置动画状态
  void resetAnimation() {
    //恢复原瓶透明状态
    final indexes = [nowLevel.animation.from, nowLevel.animation.to];

    for (final index in indexes) {
      if (index != null && index >= 0 && index < nowLevel.bottles.length) {
        nowLevel.bottles[index].transparent = false;
      }
    }

    //恢复游戏状态
    nowLevel.status = GameStatus.ready;
    nowLevel.waterStatus = WaterStatus.ready;

    //清除动画索引
    nowLevel.animation.from = null;
    nowLevel.animation.to = null;

    //清除动画对象
    from = null;
    to = null;

    //重置水柱
    waterColumnOne = Water(width: 0, height: 0);
    waterColumnTwo = Water(width: 0, height: 0);

    //清除移动目标
    movingPosition = null;
  }

  ///重置瓶子
  void restartGame() {
    debugPrint(
      '[游戏重置] '
      'boardVersion=$boardVersion, '
      'animationGeneration=$animationGeneration',
    );

    boardVersion++;
    autoGeneration++;
    animationGeneration++;

    autoMoves.clear();
    isAutoPlaying = false;
    isSolvingAuto = false;
    setState(() {
      resetAnimation();

      nowLevel.bottles = copyBottles(level.bottles);
      selectedBottle = null;
      nowLevel.steps.clear();

      hintFrom = null;
      hintTo = null;

      isWin = false;
    });
  }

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

  ///销毁后使任务失效
  @override
  void dispose() {
    debugPrint('[页面销毁]');

    boardVersion++;
    animationGeneration++;
    autoGeneration++;

    autoMoves.clear();
    super.dispose();
  }

  ///使用BFS搜索下一步提示并显示
  Future<void> showStepTips() async {
    ///不在等待状态
    if (!mounted ||
        nowLevel.status != GameStatus.ready ||
        isSolvingHint ||
        isAutoPlaying ||
        isSolvingAuto) {
      return;
    }

    final version = boardVersion;

    final start = copyBottles(nowLevel.bottles);

    setState(() {
      isSolvingHint = true;
    });

    //final sw = Stopwatch()..start();
    try {
      final solution = await compute(rBFS, start);

      if (!mounted ||
          nowLevel.status != GameStatus.ready ||
          version != boardVersion)
        return;

      if (solution.isEmpty) {
        print("无解");
        return;
      }

      final move = solution.first;

      setState(() {
        ///清空选中
        selectedBottle = null;
        hintFrom = move.from;
        hintTo = move.to;
      });
    } catch (e, stackTrace) {
      debugPrint("提示求解异常: $e");
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      if (mounted) {
        setState(() {
          isSolvingHint = false;
        });

        //debugPrint("耗时:${sw.elapsedMilliseconds}ms");

        // print("找到解,共${solution.length}步：");
        // for (var m in solution) {
        //   print("${m.from + 1}倒${m.to + 1},${m.quantity}格");
        // }
      }
    }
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
    Size:${from!.size}
    MoveBottomIndex:${from!.moveBottomIndex}
    MoveColor:${from!.moveColor}
    moveWater:${from!.moveWater}
    MoveWaterHeight:${from!.moveWaterHeight}

    To 动画瓶子
    Position:${to!.position}
    Size:${to!.size}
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

  ///倒水动画
  Future<void> playPourAnimation({
    required int id,
    required int version,
  }) async {
    /// moving 将动画瓶子移至倒水点
    setState(() {
      from!.position = movingPosition!;
    });

    await Future.delayed(const Duration(milliseconds: 300));
    if (!isAnimationCurrent(id, version)) {
      print(
        '[动画中断] mounted=$mounted，'
        '动画id=$id，当前版本=$version',
      );
      return;
    }

    /// rotate 将动画瓶子旋转至指定角度
    setState(() {
      nowLevel.status = GameStatus.rotate;
      from!.angle = math.pi / 6;
      ;
    });

    await Future.delayed(const Duration(milliseconds: 300));
    if (!isAnimationCurrent(id, version)) {
      print(
        '[动画中断] mounted=$mounted，'
        '动画id=$id，当前版本=$version',
      );
      return;
    }

    prepareWaterGeometry();

    /// pouring 倒水
    ///   flow 倒水瓶开始减少
    setState(() {
      nowLevel.status = GameStatus.pouring;
      nowLevel.waterStatus = WaterStatus.flow;
      from!.moveWaterHeight = 0;
    });

    await Future.delayed(const Duration(milliseconds: 5));
    if (!isAnimationCurrent(id, version)) {
      print(
        '[动画中断] mounted=$mounted，'
        '动画id=$id，当前版本=$version',
      );
      return;
    }

    /// pouring 倒水
    ///   flow 第一段水柱变长
    setState(() {
      waterColumnOne.height = calculateFirstStreamHeight();
    });

    await Future.delayed(const Duration(milliseconds: 150));
    if (!isAnimationCurrent(id, version)) {
      print(
        '[动画中断] mounted=$mounted，'
        '动画id=$id，当前版本=$version',
      );
      return;
    }

    /// pouring 倒水
    ///   flow 第二段水柱变长

    setState(() {
      waterColumnTwo.height = waterColumnTwo.targetHeight;
    });

    await Future.delayed(const Duration(milliseconds: 150));
    if (!isAnimationCurrent(id, version)) {
      print(
        '[动画中断] mounted=$mounted，'
        '动画id=$id，当前版本=$version',
      );
      return;
    }

    /// pouring 倒水
    ///   flow 接收瓶开始增加
    setState(() {
      to!.moveWaterHeight = to!.moveWater * bottleWaterHeight;
    });

    await Future.delayed(const Duration(milliseconds: 200));
    if (!isAnimationCurrent(id, version)) {
      print(
        '[动画中断] mounted=$mounted，'
        '动画id=$id，当前版本=$version',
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
    if (!isAnimationCurrent(id, version)) {
      print(
        '[动画中断] mounted=$mounted，'
        '动画id=$id，当前版本=$version',
      );
      return;
    }

    /// recovery 瓶子回正
    setState(() {
      nowLevel.status = GameStatus.recovery;
      from!.angle = 0.0;
    });

    await Future.delayed(const Duration(milliseconds: 300));
    if (!isAnimationCurrent(id, version)) {
      print(
        '[动画中断] mounted=$mounted，'
        '动画id=$id，当前版本=$version',
      );
      return;
    }

    /// returning 瓶子归位
    setState(() {
      nowLevel.status = GameStatus.returning;
      from!.position =
          layout.getBottlePosition(nowLevel.animation.from!) - Offset(0, 15);
    });

    await Future.delayed(const Duration(milliseconds: 300));
    if (!isAnimationCurrent(id, version)) {
      print(
        '[动画中断] mounted=$mounted，'
        '动画id=$id，当前版本=$version',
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
        from!.moveColor,
      ),
    );

    /// ready 回到等待状态
    setState(() {
      resetAnimation();
    });

    if (!mounted) return;

    ///判断胜利
    Future.delayed(const Duration(milliseconds: 100), () {
      if (!mounted ||
          id != animationGeneration ||
          version != boardVersion ||
          nowLevel.status != GameStatus.ready ||
          !nowLevel.isWin()) {
        return;
      }

      //标记关卡已完成
      LevelManager.completeLevel(level.id);

      setState(() {
        isWin = true;
        selectedBottle = null;
      });
    });
  }

  ///自动播放解
  Future<void> playAutoMoves({required int generation}) async {
    if (isAutoPlaying) {
      if (debugOutput) {
        print('[自动播放] 已在播放，忽略重复启动');
      }
      return;
    }

    setState(() {
      isAutoPlaying = true;
    });

    try {
      while (mounted && generation == autoGeneration && autoMoves.isNotEmpty) {
        final move = autoMoves.removeFirst();

        if (debugOutput) {
          print('[自动播放] 开始 ${move.from} -> ${move.to}');
        }

        selectedBottle = move.from;

        await clickBottle(move.to);

        //检测任务是否过期
        if (!mounted || generation != autoGeneration) {
          return;
        }

        await WidgetsBinding.instance.endOfFrame;

        if (!mounted || generation != autoGeneration) {
          return;
        }
      }
    } catch (e, stackTrace) {
      debugPrint('[自动播放] 发生异常：$e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      if (mounted && generation == autoGeneration) {
        setState(() {
          isAutoPlaying = false;
        });
      }

      if (debugOutput) {
        print('[自动播放] 播放循环结束');
      }
    }
  }

  /// 切换下一关
  void switchLevels() {
    final nextLevel = LevelManager.getNextLevel(level.id);

    if (nextLevel == null) return;

    level = nextLevel.copy();

    restartGame();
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
              Expanded(
                flex: 4,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final boardWidth = constraints.maxWidth;
                    final boardHeight = constraints.maxHeight;

                    layout = BoardLayout(
                      width: boardWidth,
                      height: boardHeight,
                      quantity: nowLevel.bottles.length,
                      bottleWidth: 40,
                      bottleHeight: 120,
                      horizontalGap: 25,
                      verticalGap: 25,
                    );

                    return Container(
                      color: Colors.grey,
                      width: boardWidth,
                      height: boardHeight,
                      child: Stack(
                        children: [
                          ...List.generate(nowLevel.bottles.length, (index) {
                            //获取瓶子布局
                            final placement = layout.getBottlePlacement(index);

                            return Positioned(
                              left: placement.position.dx,
                              top: placement.position.dy,
                              width: placement.size.width,
                              height: placement.size.height,
                              child: InkWell(
                                onTap:
                                    isAutoPlaying ||
                                        isSolvingAuto ||
                                        isSolvingHint
                                    ? null
                                    : () {
                                        clickBottle(index);
                                      },

                                child: FittedBox(
                                  fit: BoxFit.fill,
                                  child: BottleWidget(
                                    bottle: nowLevel.bottles[index],
                                    selected:
                                        selectedBottle == index ||
                                        index == hintFrom ||
                                        index == hintTo,
                                  ),
                                ),
                              ),
                            );
                          }),

                          if (nowLevel.status != GameStatus.ready) ...[
                            ///动画接水瓶
                            AnimatedBottleWidget(
                              bottle: to!.bottle,
                              placement: BottlePlacement(
                                position: to!.position,
                                size: to!.size,
                              ),
                              angle: to!.angle,
                              movingBottomIndex: to!.moveBottomIndex,
                              movingColor: to!.moveColor,
                              movingWater: to!.moveWater,
                              movingWaterHeight: to!.moveWaterHeight,
                            ),

                            ///动画倒水瓶
                            AnimatedBottleWidget(
                              bottle: from!.bottle,
                              placement: BottlePlacement(
                                position: from!.position,
                                size: from!.size,
                              ),
                              angle: from!.angle,
                              movingBottomIndex: from!.moveBottomIndex,
                              movingColor: from!.moveColor,
                              movingWater: from!.moveWater,
                              movingWaterHeight: from!.moveWaterHeight,
                              mouthStream: Positioned(
                                right: waterColumnOne.positioned.dx,
                                bottom: waterColumnOne.positioned.dy,
                                child: AnimatedContainer(
                                  decoration: BoxDecoration(
                                    color: typeToColor(from!.moveColor),
                                    borderRadius: BorderRadiusGeometry.only(
                                      topLeft: Radius.circular(5),
                                      topRight: Radius.circular(5),
                                    ),
                                  ),
                                  width: waterColumnOne.width,
                                  height: waterColumnOne.height,
                                  curve: Curves.fastOutSlowIn,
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
                            ),

                            ///Colors.green
                            ///水柱
                            Positioned(
                              left: waterColumnTwo.positioned.dx,
                              top: waterColumnTwo.positioned.dy,
                              child: AnimatedContainer(
                                decoration: BoxDecoration(
                                  color: typeToColor(from!.moveColor),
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

                            // debug位置提示
                            if (debugOutput) ...[
                              if (debugBottleCenter != null)
                                debugPoint(debugBottleCenter!, Colors.black),

                              if (waterJointPoint != null)
                                debugPoint(
                                  waterJointPoint!,
                                  Colors.deepOrangeAccent,
                                ),

                              debugPoint(
                                getRotatedBottlePoint(
                                  bottlePosition: from!.position,
                                  bottleSize: from!.size,
                                  localPoint: Offset(40, 0),
                                  originalSize: const Size(40, 120),
                                  angle: from!.angle,
                                ),
                                Colors.indigoAccent,
                              ),

                              if (debugBottleSurface != null)
                                debugPoint(
                                  debugBottleSurface!,
                                  Colors.blueAccent,
                                ),
                            ],
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),

              Container(
                width: double.infinity,
                color: Colors.pinkAccent,
                child: SafeArea(
                  top: false,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      const gap = 8.0;
                      const horizontalPadding = 8.0;

                      //根据可用宽度决定列数
                      final columns = constraints.maxWidth < 420 ? 2 : 4;

                      //计算每个按钮的宽度
                      final buttonWidth =
                          (constraints.maxWidth -
                              horizontalPadding * 2 -
                              gap * (columns - 1)) /
                          columns;

                      final buttons = <Widget>[
                        ElevatedButton(
                          onPressed: restartGame,
                          child: const Text("重置"),
                        ),

                        ElevatedButton(
                          onPressed:
                              nowLevel.status == GameStatus.ready &&
                                  !isAutoPlaying &&
                                  !isSolvingAuto
                              ? () {
                                  if (cancel()) print("撤销成功");
                                }
                              : null,
                          child: const Text("撤销"),
                        ),

                        ElevatedButton(
                          onPressed:
                              isSolvingHint || isAutoPlaying || isSolvingAuto
                              ? null
                              : () {
                                  showStepTips();
                                  print("开始求解");
                                },
                          child: const Text("提示"),
                        ),

                        ElevatedButton(
                          onPressed:
                              isAutoPlaying || isSolvingHint || isSolvingAuto
                              ? null
                              : () async {
                                  //final sw = Stopwatch()..start();

                                  //记录任务启动时的状态
                                  final version = boardVersion;
                                  final task = ++autoGeneration;
                                  final sourceLevel = nowLevel;

                                  setState(() {
                                    isSolvingAuto = true;
                                  });

                                  try {
                                    // debugPrint('[BFS测试] 开始求解');
                                    final result = await sourceLevel.runBFS(
                                      false,
                                    );
                                    // debugPrint('[BFS测试] 求解返回 mounted=$mounted');

                                    // if (!mounted) {
                                    //   debugPrint('[BFS测试] 页面已销毁，丢弃结果');
                                    //   return;
                                    // }

                                    if (!mounted ||
                                        version != boardVersion ||
                                        task != autoGeneration ||
                                        !identical(sourceLevel, nowLevel) ||
                                        sourceLevel.status !=
                                            GameStatus.ready) {
                                      return;
                                    }

                                    autoMoves = Queue<Move>.from(result);

                                    setState(() {
                                      isSolvingAuto = false;
                                    });

                                    await playAutoMoves(generation: task);
                                  } catch (e, stackTrace) {
                                    debugPrint('[BFS] 求解失败：$e');
                                    debugPrintStack(stackTrace: stackTrace);
                                  } finally {
                                    if (mounted &&
                                        task == autoGeneration &&
                                        isSolvingAuto) {
                                      setState(() {
                                        isSolvingAuto = false;
                                      });
                                    }
                                  }
                                },

                          child: const Text("播放"),
                        ),
                      ];

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: horizontalPadding,
                          vertical: 12,
                        ),
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          spacing: gap,
                          runSpacing: 10,
                          children: buttons.map((button) {
                            return SizedBox(width: buttonWidth, child: button);
                          }).toList(),
                        ),
                      );
                    },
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
                            if (LevelManager.getNextLevel(level.id) != null)
                              ElevatedButton(
                                onPressed: () {
                                  setState(() {
                                    switchLevels();
                                  });
                                },
                                child: Text("下一关"),
                              ),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: Text("返回选关"),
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
