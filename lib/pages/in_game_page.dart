import 'dart:collection';
import 'dart:developer' as developer;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:game/animation/animated_bottle.dart';
import 'package:game/animation/water_geometry.dart';
import 'package:game/debug/game_debug_config.dart';
import 'package:game/game/game_controller.dart';
import 'package:game/game/game_status.dart';
import 'package:game/game/bfs_solver.dart';
import 'package:game/layout/board_layout.dart';
import 'package:game/models/bottle.dart';
import 'package:game/game/level_manager.dart';
import 'package:game/models/icon.dart';
import 'package:game/models/level.dart';
import 'package:game/models/move.dart';
import 'package:game/pages/help_page.dart';
import 'package:game/tutorial/tutorial_controller.dart';
import 'package:game/widgets/animated_bottle_widget.dart';
import 'package:game/widgets/bottle_widget.dart';
import 'package:game/widgets/debug_widget.dart';
import 'package:game/widgets/paint_stream_widget.dart';
import 'package:game/models/step.dart' as game;

const double bottleHeight = 120;
const double bottleWidth = 40;

/// 源瓶相对接收瓶的倒水侧。
enum PourSide { left, right }

/// 选择与源瓶瓶口横向距离更短的接收侧。
///
/// 距离差小于 0.5 逻辑像素时选择外侧留白较大的一侧，
/// 留白相等时返回 [PourSide.left]。
PourSide selectPourSide({
  required double fromMouthX,
  required double toLeftMouthX,
  required double toRightMouthX,
  required double leftSpace,
  required double rightSpace,
}) {
  final leftDistance = (fromMouthX - toLeftMouthX).abs();
  final rightDistance = (fromMouthX - toRightMouthX).abs();

  // 距离基本相同时，选择空间更大的一侧
  if ((leftDistance - rightDistance).abs() < 0.5) {
    return leftSpace >= rightSpace ? PourSide.left : PourSide.right;
  }

  return leftDistance < rightDistance ? PourSide.left : PourSide.right;
}

/// 从给定关卡创建独立棋盘并运行对局。
class InGameInterface extends StatefulWidget {
  final Level level;

  /// 通关界面的返回目标文案，如首页或选关。
  final String massage;
  const InGameInterface({
    super.key,
    required this.level,
    required this.massage,
  });

  @override
  State<InGameInterface> createState() => _InGameInterface();
}

class _InGameInterface extends State<InGameInterface> {
  late Level level;
  GameController nowLevel = GameController(bottles: []);

  int? selectedBottle; //选择瓶子的下标

  Offset? movingPosition; //移动的位置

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
  GameDebugConfig debug = GameDebugConfig();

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

  ///
  PourSide side = PourSide.left;

  ///布局信息
  late BoardLayout layout;

  // 两段水柱的连接点
  Offset? waterJointPoint;

  //显示完成图标
  bool get displayIcon => tutorial != null;

  //完成图标大小
  IconProperties icon = IconProperties(size: bottleWidth * 0.6, gap: 15);

  //临时存储可用游戏空间
  double? boardWidths;

  //保存水柱收缩时的固定边缘，避免定位随宽度变化而跳动。
  double? secondRight;

  //关卡教程
  LevelTutorial? tutorial;

  //倒水瓶旋转中心
  Offset? debugBottleCenter;

  //
  Offset? debugBottleSurface;

  Map<String, Offset> debugSidePosition = {};

  Map<String, Size> debugSide = {};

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

    waterColumnOne.positioned = side == PourSide.left
        ? Offset(4, from!.moveBottomIndex * bottleWaterHeight + 4)
        : Offset(4, from!.moveBottomIndex * bottleWaterHeight + 4);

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

  ///关卡初始化
  @override
  void initState() {
    super.initState();
    resetAnimation();
    level = widget.level.copy();
    nowLevel.bottles = copyBottles(widget.level.bottles);
    selectedBottle = null;
    nowLevel.steps.clear();
    tutorial = tutorials[level.id];
  }

  ///销毁
  @override
  void dispose() {
    if (debug.game) {
      debugPrint('[页面销毁]');
    }

    //使任务失效
    boardVersion++;
    animationGeneration++;
    autoGeneration++;

    autoMoves.clear();
    super.dispose();
  }

  /// 将布局项换算为缩放后的瓶体位置和尺寸。
  ///
  /// 显示图标时，[itemPlacement] 的上方空间包含图标与间距。
  BottlePlacement getActualBottlePlacement(BottlePlacement itemPlacement) {
    //获取统一缩放比例
    final scale = itemPlacement.size.width / bottleWidth;

    //图标及间距占用的高度
    final iconHeight = displayIcon ? icon.height + icon.gap : 0.0;

    return BottlePlacement(
      position: itemPlacement.position + Offset(0, iconHeight * scale),
      size: Size(bottleWidth * scale, bottleHeight * scale),
    );
  }

  //判断动画版本
  bool isAnimationCurrent(int id, int version) {
    return mounted && id == animationGeneration && version == boardVersion;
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

    if (debug.game) {
      debugPrint(
        '[瓶子点击] '
        'index=$index, '
        'selected=$selectedBottle, '
        'status=${nowLevel.status}',
      );
    }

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

        final fromPosition = getActualBottlePlacement(
          layout.getBottlePlacement(fromIndex),
        );
        final fromMouthX =
            fromPosition.position.dx + fromPosition.size.width / 2;

        final toPosition = getActualBottlePlacement(
          layout.getBottlePlacement(index),
        );
        final toLeftMouthX = toPosition.position.dx;
        final toRightMouthX = toPosition.position.dx + toPosition.size.width;

        final leftSpace = toPosition.position.dx;
        final rightSpace =
            layout.width - toPosition.position.dx - toPosition.size.width;
        side = selectPourSide(
          fromMouthX: fromMouthX,
          toLeftMouthX: toLeftMouthX,
          toRightMouthX: toRightMouthX,
          leftSpace: leftSpace,
          rightSpace: rightSpace,
        );

        if (debug.visual) {
          debugSidePosition = {
            'fromMouthOffset': Offset(fromMouthX, fromPosition.position.dy),
            'toLeftMouthOffset': Offset(toLeftMouthX, toPosition.position.dy),
            'toRightMouthOffset': Offset(toRightMouthX, toPosition.position.dy),
          };

          debugSide = {
            'leftSpace': Size(leftSpace, 5),
            'rightSpace': Size(rightSpace, 5),
          };
        }

        nowLevel.animation.from = fromIndex;
        nowLevel.animation.to = index;

        initializeTheAnimatedBottle(
          fromIndex,
          index,
          getActualBottlePlacement(layout.getBottlePlacement(fromIndex)),
          getActualBottlePlacement(layout.getBottlePlacement(index)),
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
          side == PourSide.left
              ? target.dx - (bottleWaterWidth * 1.5 * scale)
              : target.dx + (bottleWaterWidth * 1.5 * scale),
          target.dy - (80 * scale),
        );

        if (mounted) {
          setState(() {});
        }

        // 等待首次渲染
        await WidgetsBinding.instance.endOfFrame;

        if (!isAnimationCurrent(id, version)) {
          if (debug.async)
            debugPrint(
              '[动画中断] '
              'mounted=$mounted, '
              'id=$id/$animationGeneration, '
              'boardVersion=$version/$boardVersion',
            );
          return;
        }

        if (debug.game) {
          debugPrint(
            '[倒水操作] '
            '$fromIndex -> $index, '
            'quantity=${nowLevel.pourWaterQuantity(fromIndex, index)}',
          );
        }

        // 播放倒水动画
        await playPourAnimation(id: id, version: version);

        if (!isAnimationCurrent(id, version)) {
          if (debug.async)
            debugPrint(
              '[动画中断] '
              'mounted=$mounted, '
              'id=$id/$animationGeneration, '
              'boardVersion=$version/$boardVersion',
            );
          return;
        }

        if (debug.animation) {
          debugState();
          debugAnimationBottle();
          debugWaterColumn();
        }
      } else {
        if (debug.game) {
          print("不能倒水");
        }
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
    if (debug.game) {
      debugPrint(
        '[游戏重置] '
        'boardVersion=$boardVersion, '
        'animationGeneration=$animationGeneration',
      );
    }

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

    if (debug.solver) {
      debugPrint('[BFS] 开始求解');
    }

    final version = boardVersion;

    final start = copyBottles(nowLevel.bottles);

    setState(() {
      isSolvingHint = true;
    });

    try {
      final sw = Stopwatch()..start();
      final result = await runBFS(bottles: start);

      if (!mounted ||
          nowLevel.status != GameStatus.ready ||
          version != boardVersion)
        return;

      if (result.solution.isEmpty) {
        if (debug.solver) debugPrint('[BFS] 无可用解');
        return;
      }

      if (debug.solver) {
        debugPrint('[BFS] 探索状态：${result.explored}');
        debugPrint('[BFS] 生成状态：${result.generated}');
        debugPrint('[BFS] 找到解：${result.solution.length} 步');
        debugPrint('[BFS] 耗时: ${sw.elapsedMilliseconds}ms');
      }

      final move = result.solution.first;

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
      }
    }
  }

  ///倒水动画
  Future<void> playPourAnimation({
    required int id,
    required int version,
  }) async {
    /// moving 将动画瓶子移至倒水点
    debugAnimationStage('移动', 0);
    setState(() {
      from!.position = movingPosition!;
    });

    await Future.delayed(const Duration(milliseconds: 300));
    if (!isAnimationCurrent(id, version)) {
      if (debug.async)
        debugPrint(
          '[动画中断] '
          'mounted=$mounted, '
          'id=$id/$animationGeneration, '
          'boardVersion=$version/$boardVersion',
        );
      return;
    }

    /// rotate 将动画瓶子旋转至指定角度
    debugAnimationStage('旋转', 0);
    setState(() {
      nowLevel.status = GameStatus.rotate;
      side == PourSide.left
          ? from!.angle = math.pi / 6
          : from!.angle = -math.pi / 6;
    });

    await Future.delayed(const Duration(milliseconds: 300));
    if (!isAnimationCurrent(id, version)) {
      if (debug.async)
        debugPrint(
          '[动画中断] '
          'mounted=$mounted, '
          'id=$id/$animationGeneration, '
          'boardVersion=$version/$boardVersion',
        );
      return;
    }

    final geometry = WaterGeometryCalculator(
      from: from!,
      to: to!,
      bottleWaterHeight: bottleWaterHeight,
      bottleWaterWidth: bottleWaterWidth,
      side: side,
    ).calculate();

    if (debug.water) {
      debugPrint('''
      [水柱几何计算]
      连接点：${geometry.jointPoint}
      接收液面：${geometry.receiverSurface}

      第一段水柱：
      Height: ${geometry.firstStreamHeight}

      第二段水柱：
      Position: ${geometry.secondStreamPosition}
      Width: ${geometry.secondStreamWidth}
      Height: ${geometry.secondStreamHeight}
      ''');
    }

    /// pouring 倒水
    ///   flow 倒水瓶开始减少
    setState(() {
      nowLevel.status = GameStatus.pouring;
      nowLevel.waterStatus = WaterStatus.flow;

      from!.moveWaterHeight = 0;

      waterJointPoint = geometry.jointPoint;
      debugBottleSurface = geometry.receiverSurface;

      waterColumnTwo.positioned = geometry.secondStreamPosition;

      waterColumnTwo.width = geometry.secondStreamWidth;

      // 在水柱开始收缩之前计算一次
      secondRight =
          boardWidths! - (waterColumnTwo.positioned.dx + waterColumnTwo.width);

      waterColumnTwo.targetHeight = geometry.secondStreamHeight;
    });

    await Future.delayed(const Duration(milliseconds: 5));
    if (!isAnimationCurrent(id, version)) {
      if (debug.async)
        debugPrint(
          '[动画中断] '
          'mounted=$mounted, '
          'id=$id/$animationGeneration, '
          'boardVersion=$version/$boardVersion',
        );
      return;
    }

    /// pouring 倒水
    ///   flow 第一段水柱变长
    debugAnimationStage('第一段水柱变长', 0);
    setState(() {
      waterColumnOne.height = geometry.firstStreamHeight;
    });

    await Future.delayed(const Duration(milliseconds: 150));
    if (!isAnimationCurrent(id, version)) {
      if (debug.async)
        debugPrint(
          '[动画中断] '
          'mounted=$mounted, '
          'id=$id/$animationGeneration, '
          'boardVersion=$version/$boardVersion',
        );
      return;
    }

    /// pouring 倒水
    ///   flow 第二段水柱变长
    debugAnimationStage('第二段水柱变长', 0);
    setState(() {
      waterColumnTwo.height = waterColumnTwo.targetHeight;
    });

    await Future.delayed(const Duration(milliseconds: 150));
    if (!isAnimationCurrent(id, version)) {
      if (debug.async)
        debugPrint(
          '[动画中断] '
          'mounted=$mounted, '
          'id=$id/$animationGeneration, '
          'boardVersion=$version/$boardVersion',
        );
      return;
    }

    /// pouring 倒水
    ///   flow 接收瓶开始增加
    debugAnimationStage('倒水瓶接收水', 0);
    setState(() {
      to!.moveWaterHeight = to!.moveWater * bottleWaterHeight;
    });

    await Future.delayed(const Duration(milliseconds: 200));
    if (!isAnimationCurrent(id, version)) {
      if (debug.async)
        debugPrint(
          '[动画中断] '
          'mounted=$mounted, '
          'id=$id/$animationGeneration, '
          'boardVersion=$version/$boardVersion',
        );
      return;
    }

    /// pouring 倒水
    ///   done 水柱结束
    debugAnimationStage('水柱消失', 0);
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
      if (debug.async)
        debugPrint(
          '[动画中断] '
          'mounted=$mounted, '
          'id=$id/$animationGeneration, '
          'boardVersion=$version/$boardVersion',
        );
      return;
    }

    /// recovery 瓶子回正
    debugAnimationStage('瓶子回正', 0);
    setState(() {
      nowLevel.status = GameStatus.recovery;
      from!.angle = 0.0;
    });

    await Future.delayed(const Duration(milliseconds: 300));
    if (!isAnimationCurrent(id, version)) {
      if (debug.async)
        debugPrint(
          '[动画中断] '
          'mounted=$mounted, '
          'id=$id/$animationGeneration, '
          'boardVersion=$version/$boardVersion',
        );
      return;
    }

    /// returning 瓶子归位
    debugAnimationStage('返回原位', 0);
    setState(() {
      nowLevel.status = GameStatus.returning;
      // from!.position =
      //     layout.getBottlePosition(nowLevel.animation.from!) - Offset(0, 15);
      from!.position =
          getActualBottlePlacement(
            layout.getBottlePlacement(nowLevel.animation.from!),
          ).position -
          Offset(0, 15);
    });

    await Future.delayed(const Duration(milliseconds: 300));
    if (!isAnimationCurrent(id, version)) {
      if (debug.async)
        debugPrint(
          '[动画中断] '
          'mounted=$mounted, '
          'id=$id/$animationGeneration, '
          'boardVersion=$version/$boardVersion',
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
    debugAnimationStage('动画完成', 0);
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
      if (debug.animation) {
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

        if (debug.animation) {
          print('[自动播放] 开始 ${move.from} -> ${move.to}');
        }

        selectedBottle = move.from;

        await clickBottle(move.to);

        //检测任务是否过期
        if (!mounted || generation != autoGeneration) {
          if (debug.async) {
            debugPrint(
              '[播放中断] '
              'mounted=$mounted, '
              'id=$generation/$autoGeneration, ',
            );
          }
          return;
        }

        await WidgetsBinding.instance.endOfFrame;

        if (!mounted || generation != autoGeneration) {
          if (debug.async) {
            if (debug.async) {
              debugPrint(
                '[播放中断] '
                'mounted=$mounted, '
                'id=$generation/$autoGeneration, ',
              );
            }
          }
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

      if (debug.animation) {
        print('[自动播放] 播放循环结束');
      }
    }
  }

  /// 有下一关时复制关卡、刷新教程并重置当前对局页。
  void switchLevels() {
    final nextLevel = LevelManager.getNextLevel(level.id);

    if (nextLevel == null) return;

    level = nextLevel.copy();

    tutorial = tutorials[level.id];

    //displayIcon;

    restartGame();
  }

  ///DEBUG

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

  void debugAnimationStage(String stage, [int mill = 0]) async {
    if (mill != 0) {
      final task = developer.TimelineTask();

      task.start('AnimationStage', arguments: {'stage': stage});

      try {
        await Future.delayed(Duration(milliseconds: mill));
      } finally {
        task.finish();
      }
    }

    if (!debug.animation) return;

    debugPrint(
      '[动画阶段] $stage | '
      'gameStatus=${nowLevel.status} | '
      'waterStatus=${nowLevel.waterStatus}',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: const Color(0xffA3DCCD),
        title: Text(
          "关卡${level.id}",
          style: TextStyle(
            fontSize: 20,
            letterSpacing: 3,
            color: const Color(0xff313846),
          ),
        ),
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

                    final itemHeight =
                        bottleHeight + (displayIcon ? icon.size + icon.gap : 0);

                    boardWidths = boardWidth;

                    final newLayout = developer.Timeline.timeSync(
                      'BoardLayout.create',
                      () => layout = BoardLayout(
                        width: boardWidth,
                        height: boardHeight,
                        quantity: nowLevel.bottles.length,
                        bottleWidth: bottleWidth,
                        bottleHeight: itemHeight,
                        horizontalGap: 25,
                        verticalGap: 25,
                      ),
                    );

                    final placements = developer.Timeline.timeSync(
                      'BoardLayout.placements',
                      () => List.generate(
                        nowLevel.bottles.length,
                        (index) => newLayout.getBottlePlacement(index),
                      ),
                    );

                    return Container(
                      color: const Color(0xffF2D9B3),
                      width: boardWidth,
                      height: boardHeight,
                      child: Stack(
                        children: [
                          ...List.generate(nowLevel.bottles.length, (index) {
                            //获取瓶子布局
                            // final placement = layout.getBottlePlacement(index);

                            return Positioned(
                              left: placements[index].position.dx,
                              top: placements[index].position.dy,
                              width: placements[index].size.width,
                              height: placements[index].size.height,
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
                                  fit: BoxFit.contain,
                                  child: SizedBox(
                                    width: bottleWidth,
                                    height: itemHeight,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (displayIcon) ...[
                                          Image.asset(
                                            isBottleFinished(
                                                  nowLevel.bottles[index],
                                                )
                                                ? 'assets/images/tutorial/finished.png'
                                                : 'assets/images/tutorial/unfinished.png',
                                            width: icon.width,
                                            height: icon.height,
                                            fit: BoxFit.contain,
                                            color:
                                                nowLevel
                                                    .bottles[index]
                                                    .transparent
                                                ? Colors.transparent
                                                : null,
                                          ),
                                          SizedBox(height: icon.gap),
                                        ],
                                        SizedBox(
                                          width: bottleWidth,
                                          height: bottleHeight,
                                          child: BottleWidget(
                                            bottle: nowLevel.bottles[index],
                                            selected:
                                                selectedBottle == index ||
                                                index == hintFrom ||
                                                index == hintTo,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),

                          if (tutorial != null)
                            Positioned(
                              top: 20,
                              left: 0,
                              right: 0,
                              child: Center(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      selectedBottle == null &&
                                              nowLevel.status ==
                                                  GameStatus.ready
                                          ? tutorial!.steps[0].message
                                          : nowLevel.status == GameStatus.ready
                                          ? tutorial!.steps[1].message
                                          : tutorial!.steps[2].message,
                                      style: TextStyle(
                                        fontSize: 18,
                                        color: const Color(0xff313846),
                                      ),
                                    ),

                                    SizedBox(width: 8),

                                    RawMaterialButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => HelpPage(),
                                          ),
                                        );
                                      },
                                      elevation: 2.0,
                                      fillColor: Colors.white,
                                      padding: EdgeInsets.all(
                                        bottleWidth * 0.2,
                                      ),
                                      constraints: const BoxConstraints(
                                        minWidth: 48,
                                        minHeight: 48,
                                      ),
                                      shape: CircleBorder(),
                                      child: SvgPicture.asset(
                                        'assets/images/icons/question.svg',
                                        width: bottleWidth * 0.4,
                                        height: bottleWidth * 0.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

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
                                right: side == PourSide.left
                                    ? waterColumnOne.positioned.dx
                                    : null,
                                left: side == PourSide.right
                                    ? waterColumnOne.positioned.dx
                                    : null,
                                bottom: waterColumnOne.positioned.dy,
                                child: RepaintBoundary(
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

                                      if (debug.game) {
                                        debugState();
                                      }
                                      if (debug.animation) {
                                        debugAnimationBottle();
                                      }
                                      if (debug.water) {
                                        debugWaterColumn();
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ),

                            ///水柱
                            Positioned(
                              left: side == PourSide.left
                                  ? waterColumnTwo.positioned.dx
                                  : null,
                              right: side == PourSide.right
                                  ? secondRight
                                  : null,
                              top: waterColumnTwo.positioned.dy,
                              child: RepaintBoundary(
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

                                    if (debug.game) {
                                      debugState();
                                    }
                                    if (debug.animation) {
                                      debugAnimationBottle();
                                    }
                                    if (debug.water) {
                                      debugWaterColumn();
                                    }
                                  },
                                ),
                              ),
                            ),

                            // debug位置提示
                            if (debug.visual) ...[
                              //交叉点
                              if (waterJointPoint != null)
                                debugPoint(
                                  waterJointPoint!,
                                  Colors.deepOrangeAccent,
                                ),
                              //液面
                              if (debugBottleSurface != null)
                                debugPoint(
                                  debugBottleSurface!,
                                  Colors.blueAccent,
                                ),
                              // 'fromMouthOffset': Offset(fromMouthX,fromPosition.position.dy),
                              // 'toLeftMouthOffset': Offset(toLeftMouthX,toPosition.position.dy),
                              // 'toRightMouthOffset': Offset(toRightMouthX,toPosition.position.dy),
                              if (debugSidePosition['fromMouthOffset'] != null)
                                debugPoint(
                                  debugSidePosition['fromMouthOffset']!,
                                  Colors.deepPurple,
                                ),
                              if (debugSidePosition['toLeftMouthOffset'] !=
                                  null)
                                debugPoint(
                                  debugSidePosition['toLeftMouthOffset']!,
                                  Colors.brown,
                                ),
                              if (debugSidePosition['toRightMouthOffset'] !=
                                  null)
                                debugPoint(
                                  debugSidePosition['toRightMouthOffset']!,
                                  Colors.cyan,
                                ),

                              debugPoint(
                                waterColumnTwo.positioned,
                                Colors.black87,
                              ),
                              // 'leftSpace': Size(leftSpace, 5),
                              // 'rightSpace': Size(rightSpace, 5),
                              if (debugSide['leftSpace'] != null)
                                debugContainer(
                                  Offset(0, 30),
                                  debugSide['leftSpace']!,
                                  Colors.cyan,
                                ),
                              if (debugSide['rightSpace'] != null)
                                debugContainer(
                                  Offset(0, 0),
                                  debugSide['rightSpace']!,
                                  Colors.cyan,
                                  false,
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
                color: const Color(0xffA3DCCD),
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
                          child: const Text(
                            "重置",
                            style: TextStyle(
                              fontSize: 13,
                              letterSpacing: 3,
                              color: Color(0xff313846),
                            ),
                          ),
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
                          child: const Text(
                            "撤销",
                            style: TextStyle(
                              fontSize: 13,
                              letterSpacing: 3,
                              color: Color(0xff313846),
                            ),
                          ),
                        ),

                        ElevatedButton(
                          onPressed:
                              isSolvingHint || isAutoPlaying || isSolvingAuto
                              ? null
                              : () {
                                  showStepTips();
                                },
                          child: const Text(
                            "提示",
                            style: TextStyle(
                              fontSize: 13,
                              letterSpacing: 3,
                              color: Color(0xff313846),
                            ),
                          ),
                        ),

                        ElevatedButton(
                          onPressed:
                              isAutoPlaying || isSolvingHint || isSolvingAuto
                              ? null
                              : () async {
                                  //记录任务启动时的状态
                                  final version = boardVersion;
                                  final task = ++autoGeneration;
                                  final sourceLevel = nowLevel;
                                  final start = copyBottles(nowLevel.bottles);

                                  setState(() {
                                    isSolvingAuto = true;
                                  });

                                  try {
                                    final sw = Stopwatch()..start();
                                    if (debug.solver) {
                                      debugPrint('[BFS] 开始求解');
                                    }

                                    final result = await runBFS(bottles: start);

                                    if (result.solution.isEmpty) {
                                      if (debug.solver) {
                                        debugPrint('[BFS] 无可用解');
                                      }
                                      return;
                                    }

                                    if (debug.solver) {
                                      debugPrint(
                                        '[BFS] 探索状态：${result.explored}',
                                      );
                                      debugPrint(
                                        '[BFS] 生成状态：${result.generated}',
                                      );
                                      debugPrint(
                                        '[BFS] 找到解：${result.solution.length} 步',
                                      );
                                      debugPrint(
                                        '[BFS] 耗时: ${sw.elapsedMilliseconds}ms',
                                      );
                                    }

                                    if (!mounted ||
                                        version != boardVersion ||
                                        task != autoGeneration ||
                                        !identical(sourceLevel, nowLevel) ||
                                        sourceLevel.status !=
                                            GameStatus.ready) {
                                      return;
                                    }

                                    autoMoves = Queue<Move>.from(
                                      result.solution,
                                    );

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

                          child: const Text(
                            "播放",
                            style: TextStyle(
                              fontSize: 13,
                              letterSpacing: 3,
                              color: Color(0xff313846),
                            ),
                          ),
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
                    width: 300,
                    height: 230,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Text(
                          "恭喜通关\n用了${nowLevel.usedSteps()}步",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            letterSpacing: 1,
                            wordSpacing: 1,
                            color: const Color(0xff313846),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            if (LevelManager.getNextLevel(level.id) != null)
                              ElevatedButton(
                                onPressed: switchLevels,
                                child: Text(
                                  "下一关",
                                  style: TextStyle(
                                    fontSize: 13,
                                    letterSpacing: 3,
                                    color: const Color(0xff313846),
                                  ),
                                ),
                              ),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: Text(
                                "返回${widget.massage}",
                                style: TextStyle(
                                  fontSize: 13,
                                  letterSpacing: 3,
                                  color: const Color(0xff313846),
                                ),
                              ),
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
