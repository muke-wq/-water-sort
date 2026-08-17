import 'package:game/models/bottle.dart';
import 'package:game/models/level.dart';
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

///动画数据(准备弃用?)
class AnimationData {
  int? from;
  int? to;

  double angle = 0;

  bool showWater = false;

  //Offset waterPosition = Offset.zero;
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

  List<Move> canMoves = [];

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

  /// 将颜料从 [from] 瓶倒入 [to] 瓶。
  ///
  /// - [from]：来源瓶子的下标
  /// - [to]：目标瓶子的下标
  /// - [quantity]：可选，直接指定倒水数量
  /// 
  /// 返回本次倒水的数量；
  /// 
  /// 如果两个瓶子之间不能倒水，则返回 0 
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
}
