import 'dart:math';
import 'package:game/models/bottle.dart';
import 'package:game/models/level.dart';
import 'package:game/models/move.dart';
import 'package:game/models/step.dart' as game;

/// # 关卡生成
///
///负责游戏关卡的创建、生成、初始化
///
/// ## 核心组件
///
///- [LevelTemplate]：随机关卡的模板
///- [CreateLevelController]：负责关卡生成流程
///
/// ## 职责
///
/// 1. 生成符合规则的瓶子排列。
/// 2. 初始化关卡数据。
///
/// 生成器用于随机生成实验，正式选关流程使用固定关卡。

///随机关卡模版
///
///- [colorCount]：颜色瓶数量
///- [emptyCount]：空瓶数量
///- [times]：随机打乱次数
class LevelTemplate {
  int colorCount;
  int emptyCount;
  int times;
  LevelTemplate(this.colorCount, this.emptyCount, [this.times = 50]);
}

///关卡生成控制
///
///- [id]：关卡id
///- [template]：关卡模版
///- [bottles]：瓶子组
///- [moves]：移动步
///- [previousStep]：上一步
class CreateLevelController {
  int id;
  LevelTemplate template;
  List<Bottle> bottles = [];
  List<Move> moves = [];
  game.Step? previousStep;

  int count = 1;

  CreateLevelController(this.id, this.template);

  ///按模板生成完成状态
  void createSolvedLevel() {
    int colorCount = ColorType.values.length;

    for (int i = 0; i < template.colorCount; i++) {
      ColorType color = ColorType.values[i % colorCount];
      bottles.add(Bottle([color, color, color, color]));
    }

    for (int i = 0; i < template.emptyCount; i++) {
      bottles.add(Bottle([]));
    }
  }

  ///所有倒颜料步骤集(包含颜色不相同步骤)
  void getAllPossibleMoves() {
    moves.clear();
    for (int from = 0; from < bottles.length; from++) {
      for (int to = 0; to < bottles.length; to++) {
        if (from == to) continue;
        if (bottles[from].colors.isEmpty) continue;
        if (bottles[to].colors.length == Bottle.capacity) continue;

        if (previousStep != null) {
          if (previousStep!.from == from && previousStep!.to == to ||
              (previousStep!.from == to && previousStep!.to == from)) {
            continue;
          }
        }

        moves.add(Move(from, to));
      }
    }
  }

  ///计算步骤权重分
  int scoreMove(Move move, List<Bottle> bottles) {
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

  ///按权重打乱
  void shuffleLevel() {
    if (moves.isEmpty) {
      return;
    }

    int totalWeight = 0;

    //计算总权重
    for (final move in moves) {
      totalWeight += move.source;
    }

    Random random = Random();
    int number = random.nextInt(totalWeight);

    for (final move in moves) {
      number -= move.source;

      if (number < 0) {
        ColorType color = bottles[move.from].colors.last;

        int quantity = pouringWater(
          bottles[move.from],
          bottles[move.to],
          condition: false,
        );

        if (quantity > 0) {
          previousStep = game.Step(move.from, move.to, quantity, color);
          print("第$count次: 把${move.from}中的$quantity块$color倒进了${move.to}");
          count++;
        }

        return;
      }
    }
  }

  /// 从满同色瓶和空瓶开始执行加权打乱。
  /// 当前实现没有可解性验证步骤。
  Level createLevel() {
    bottles.clear();
    moves.clear();
    previousStep = null;
    createSolvedLevel();
    for (int i = 0; i < template.times; i++) {
      getAllPossibleMoves();
      for (final move in moves) {
        move.source = scoreMove(move, bottles);
      }
      shuffleLevel();
    }

    int mixedBottleCount = 0;

    for (final bottle in bottles) {
      if (bottle.colors.toSet().length > 1) {
        mixedBottleCount++;
      }
    }

    print("混色瓶数量：$mixedBottleCount");

    return Level(id, bottles);
  }
}
