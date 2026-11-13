import 'dart:collection';

import 'package:flutter/cupertino.dart';
import 'package:game/game/game_controller.dart';
import 'package:game/models/step.dart';

import 'bottle.dart';
import 'level.dart';

List<Move> bfs({
  required List<Bottle> start,
  required bool Function(List<Bottle>) isGoal,
  required String Function(List<Bottle>) getKey,
  required List<Move> Function(List<Bottle>) getPossibleMoves,
  required List<Bottle> Function(List<Bottle>, Move) createNextStates,
}) {
  final queue = Queue<List<Bottle>>();
  queue.add(start);
  int explored = 0;
  int generated = 0;

  final startKey = getKey(start);

  // 已经探索过的状态
  final visited = <String>{startKey};

  // 记录每个状态从哪里来
  final parentKey = <String, String>{};

  // 记录到达每个状态时执行的操作
  final parentMove = <String, Move>{};

  while (queue.isNotEmpty) {
    final current = queue.removeFirst();
    final currentKey = getKey(current);

    explored++;
    // 第一次找到目标状态，就是最短路径
    if (isGoal(current)) {
      final path = <Move>[];
      var key = currentKey;

      // 从终点反向追溯到起点
      while (key != startKey) {
        path.add(parentMove[key]!);
        key = parentKey[key]!;
      }

      // print('探索状态：$explored');
      // print('生成状态：$generated');

      return path.reversed.toList();
    }

    for (final move in getPossibleMoves(current)) {
      final next = createNextStates(current, move);
      final nextKey = getKey(next);
      generated++;

      if (visited.contains(nextKey)) continue;

      visited.add(nextKey);

      // 记住这个状态的来源
      parentKey[nextKey] = currentKey;
      parentMove[nextKey] = move;

      queue.add(next);
    }
  }

  // 无解
  return [];
}

///计算 瓶子 表面相同颜色数量
///
///- [bottle]：瓶子
///
///瓶子为空时返回 0
int countTopColor(Bottle bottle) {
  if (bottle.colors.isEmpty) return 0;

  ColorType top = bottle.colors.last;

  int count = 0;

  for (int i = bottle.colors.length - 1; i >= 0; i--) {
    if (bottle.colors[i] == top) {
      count++;
    } else {
      break;
    }
  }

  return count;
}

///将瓶子组转换为字符串
///
///- [bottles]：瓶子组
///
///输出 颜色,颜色,... | 形式字符串
///例：1,1,1,1|2,2,2,2||
String getKey(List<Bottle> bottles) {
  final keys = bottles.map((b) {
    return b.colors.map((c) => c.index).join(',');
  }).toList();

  keys.sort();

  return keys.join('|');
}

///判断瓶子完成状态
///
///- [bottles]：瓶子组
bool isGoal(List<Bottle> bottles) {
  return bottles.every(
    (bottle) =>
        bottle.colors.isEmpty ||
        bottle.colors.length == Bottle.capacity &&
            bottle.colors.every((color) => color == bottle.colors.first),
  );
}

///获取合法行动集
///
///- [bottles]：瓶子组
///
///
List<Move> getPossibleMoves(List<Bottle> bottles) {
  List<Move> canMoves = [];
  for (int from = 0; from < bottles.length; from++) {
    for (int to = 0; to < bottles.length; to++) {
      if (from == to) {
        continue;
      }
      if (canPourTo(bottles[from], bottles[to])) {
        int count = countTopColor(bottles[from]);

        int space = Bottle.capacity - bottles[to].colors.length; //剩余空间

        int quantity = count < space ? count : space;
        canMoves.add(Move(from, to, quantity));
      }
    }
  }
  return canMoves;
}

///创建下一步状态
///
///- [current]：当前状态
///- [move]：行动
///
List<Bottle> createNextStates(List<Bottle> current, Move move) {
  final next = current.map((b) => b.copy()).toList();
  pouringWater(
    next[move.from],
    next[move.to],
    quantity: move.quantity,
    condition: false,
  );
  return next;
}

///获取下一步所有状态
///
///- [current]：当前状态
Iterable<List<Bottle>> getNextStates(List<Bottle> current) {
  var moves = getPossibleMoves(current);

  return moves.map((move) => createNextStates(current, move));
}

///使用BFS计算结果
///
///返回值：
///- 找到结果返回最短路径 List<Move>
///- 未找到结果返回空 []
List<Move> rBFS(List<Bottle> bottles) {
  final sw = Stopwatch()..start();

  final result = bfs(
    start: bottles,
    isGoal: isGoal,
    getPossibleMoves: getPossibleMoves,
    createNextStates: createNextStates,
    getKey: getKey,
  );

  //sw.stop();
  //debugPrint('[Worker] BFS计算耗时: ${sw.elapsedMilliseconds}ms');

  return result.isNotEmpty ? result : [];
}
