import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:game/game/create_level_controller.dart';
import 'package:game/game/bfs_solver.dart';
import 'package:game/models/bottle.dart';
import 'package:game/models/move.dart';
import 'package:game/models/step.dart';
import 'package:game/game/game_status.dart';

///判断瓶子 [pour] 能否向瓶子 [receive] 倒水
///
/// - [pour]：倒水瓶子
/// - [receive]：接收瓶子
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

///动画数据
class AnimationData {
  int? from;
  int? to;
}

class GameController {
  //游戏状态
  GameStatus status = GameStatus.ready;
  //颜料块状态
  WaterStatus waterStatus = WaterStatus.ready;

  //瓶子数据
  List<Bottle> bottles;

  List<Step> steps = [];

  List<Move> moves = [];

  //合法步骤的步骤集
  List<Move> canMoves = [];

  //包含不合法的步骤(颜色不相同)的步骤集
  List<Move> allMoves = [];

  AnimationData animation = AnimationData();

  GameController({required this.bottles});

  //***************************************//
  //  瓶子相关逻辑
  //***************************************//

  ///判断瓶子 [pourIndex] 能否向瓶子 [receiveIndex] 倒水
  ///
  /// - [pourIndex]：倒水瓶子的下标
  /// - [receiveIndex]：接收瓶子的下标
  bool canPourToIndex(int pourIndex, int receiveIndex) {
    return canPourTo(bottles[pourIndex], bottles[receiveIndex]);
  }

  ///返回瓶子 [pourIndex] 可向瓶子 [receiveIndex] 倒水的数量
  ///
  /// 如果不能倒水：返回 0
  ///
  /// - [pourIndex]：倒水瓶子的下标
  /// - [receiveIndex]：接收瓶子的下标
  int pourWaterQuantity(int pourIndex, int receiveIndex) {
    if (!canPourToIndex(pourIndex, receiveIndex)) {
      return 0;
    }

    int count = countTopColor(pourIndex);

    int space = Bottle.capacity - bottles[receiveIndex].colors.length; //剩余空间

    return count < space ? count : space; //可以倒的数量
  }

  /// 将颜料从 [pourIndex] 瓶倒入 [receiveIndex] 瓶。
  ///
  /// - [pourIndex]：来源瓶子的下标
  /// - [receiveIndex]：目标瓶子的下标
  /// - [quantity]：可选，直接指定倒水数量
  /// - [condition]：是否启用颜色判断，默认为 true (启用)
  ///
  /// 返回本次倒水的数量；
  /// 不启用颜色判断：若没有指定[quantity]，则默认倒一格颜料
  ///
  /// 如果两个瓶子之间不能倒水，则返回 0
  int pouringWater(
    int pourIndex,
    int receiveIndex, {
    int? quantity,
    bool condition = true,
  }) {
    if (condition == false) {
      quantity ??= 1;

      if (bottles[pourIndex].colors.length < quantity ||
          Bottle.capacity - bottles[receiveIndex].colors.length < quantity) {
        return 0;
      }

      for (int i = 0; i < quantity; i++) {
        bottles[receiveIndex].colors.add(
          bottles[pourIndex].colors.removeLast(),
        );
      }

      return quantity;
    }

    int moveCount = pourWaterQuantity(pourIndex, receiveIndex);
    if (moveCount == 0) {
      return 0;
    }

    if (quantity != null) //如果有指定倒颜料数量
    {
      if (quantity > moveCount) {
        return 0;
      }

      for (int i = 0; i < quantity; i++) {
        bottles[receiveIndex].colors.add(
          bottles[pourIndex].colors.removeLast(),
        );
      }
      return quantity;
    }

    for (int i = 0; i < moveCount; i++) {
      bottles[receiveIndex].colors.add(bottles[pourIndex].colors.removeLast());
    }

    return moveCount;
  }

  ///计算 瓶子[index] 表面相同颜色数量
  ///
  ///- [index]：瓶子下标
  ///
  ///瓶子为空时返回 0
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
    int colorCount = ColorType.values.length;

    for (int i = 0; i < template.colorCount; i++) {
      ColorType color = ColorType.values[i % colorCount];
      bottles.add(Bottle([color, color, color, color]));
    }

    for (int i = 0; i < template.emptyCount; i++) {
      bottles.add(Bottle([]));
    }
  }

  ///当前可移动步骤集
  void getPossibleMoves() {
    for (int from = 0; from < bottles.length; from++) {
      for (int to = 0; to < bottles.length; to++) {
        if (from == to) {
          continue;
        }
        if (canPourToIndex(from, to)) {
          canMoves.add(Move(from, to));
        }
      }
    }
  }

  ///所有倒颜料步骤集(包含颜色不相同步骤)
  void getAllMoves() {
    for (int from = 0; from < bottles.length; from++) {
      for (int to = 0; to < bottles.length; to++) {
        if (from == to) {
          continue;
        }
        if (bottles[from].colors.isEmpty) {
          continue;
        }
        if (bottles[to].colors.length == Bottle.capacity) {
          continue;
        }
        allMoves.add(Move(from, to));
      }
    }
  }

  ///计算步骤权重分
  int scoreMove(Move move) {
    int score = 10;
    Bottle from = bottles[move.from];
    Bottle to = bottles[move.to];

    //倒入非空瓶
    if (to.colors.isNotEmpty) {
      score += 10;

      //倒完产生混合
      if (from.colors.last != to.colors.last) {
        score += 20;
      }
    }

    return score;
  }

  ///给步骤集内每一个计算权重
  void allMoveScore() {
    if (allMoves.isEmpty) {
      getAllMoves();
    }
    for (final move in allMoves) {
      move.source = scoreMove(move);
    }
  }

  ///按权重打乱
  void shuffleLevel(List<Bottle> bottles) {
    int totalWeight = 0;

    //计算总权重
    for (final move in allMoves) {
      totalWeight += move.source;
    }

    Random random = Random();
    int number = random.nextInt(totalWeight);

    for (final move in allMoves) {
      number -= move.source;

      if (number < 0) {
        pouringWater(move.from, move.to, condition: false);
        return;
      }
    }
  }

  ///当前使用的步数
  int usedSteps() {
    return steps.length;
  }

  ///判断游戏胜利 <br>
  ///胜利条件：
  ///每一个瓶子内
  /// - 颜色为空 <br>
  /// 或
  /// - 颜色一致
  ///
  bool isWin() {
    return bottles.every(
      (bottle) =>
          bottle.colors.isEmpty ||
          bottle.colors.length == Bottle.capacity &&
              bottle.colors.every((color) => color == bottle.colors.first),
    );
  }

  ///输出Move
  void printMove(Move move) {
    final canSolve = rBFS(bottles);

    if (canSolve.isNotEmpty) {
      print("找到解,共${canSolve.length}步：");
      for (var m in canSolve) {
        print("${m.from + 1}倒${m.to + 1},${m.quantity}格");
      }
    } else {
      print("未找到解!");
    }
  }

  Future<List<Move>>  runBFS([bool debug = false]) async {
    List<Move> canSolve = await compute(rBFS, bottles) ;
    if (!debug) return canSolve;

    if (canSolve.isNotEmpty) {
      print("找到解,共${canSolve.length}步：");
      for (var m in canSolve) {
        print("${m.from + 1}倒${m.to + 1},${m.quantity}格");
      }
    } else {
      print("未找到解!");
    }
    return canSolve;
  }



  // bool playSteps(Move move) {

  //   return
  // }
}
