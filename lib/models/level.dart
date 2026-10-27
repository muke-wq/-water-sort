import 'dart:math';

import 'package:flutter/material.dart';
import 'package:game/models/bottle.dart';
import 'package:game/models/step.dart' as game;

///存储固定关卡
///
///- [id]：关卡id
///- [bottles]：瓶子数据
///- [unlocked]：关卡锁
///- [completed]：关卡已通关
class Level {
  final int id;
  final List<Bottle> bottles;
  bool unlocked;
  bool completed;
  Level(this.id, this.bottles, {this.unlocked = false, this.completed = false});

  Level copy() =>
      Level(id, copyBottles(bottles), unlocked: unlocked, completed: completed);
}

///Random level template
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

///可移动步
///
///- [from]：来源
///- [to]：目标
///- [quantity]：倒水数量
///- [source]：分数
class Move {
  int from;
  int to;
  int quantity;
  int source;
  Move(this.from, this.to, [this.quantity = 1, this.source = 0]);
}

///输出Move
void printMove(Move move) {
  print("${move.from + 1}倒${move.to + 1},${move.quantity}格,${move.source}分");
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

  ///生成关卡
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

      // final count = bottles.fold(
      //   0,
      //   (sum, bottle) => sum + bottle.colors.length,
      // );

      // print("第 ${i + 1} 次打乱：$count");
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

  ///
  ///
  ///
  String getKey(List<Bottle> bottles) {
    return bottles.map((b) => b.colors.map((c) => c.index).join(',')).join('|');
  }

  ///
  ///
  ///
  List<List<String>> BottleToKey(List<Bottle> bottles) {
    return bottles
        .map((b) => b.colors.map((c) => c.index.toString()).toList())
        .toList();
  }
}
