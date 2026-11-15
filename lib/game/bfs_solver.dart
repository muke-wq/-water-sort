import 'dart:collection';
import 'package:flutter/foundation.dart';
import 'package:game/models/move.dart';
import '../models/bottle.dart';

/// BFS 路径和统计。已完成与无解时，[solution] 均为空。
///
/// [explored] 统计出队状态，[generated] 统计去重前生成的后继。
class BfsResult {
  final List<Move> solution;

  // 搜索统计
  final int explored;
  final int generated;

  const BfsResult({
    required this.solution,
    required this.explored,
    required this.generated,
  });
}

/// 按操作次数逐层搜索并返回首个目标的路径。
/// 状态在入队时去重，后继生成须保留已入队状态的内容。
BfsResult bfs({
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

      return BfsResult(
        solution: path.reversed.toList(),
        explored: explored,
        generated: generated,
      );
    }

    for (final move in getPossibleMoves(current)) {
      final next = createNextStates(current, move);
      final nextKey = getKey(next);
      generated++;

      if (visited.contains(nextKey)) continue;

      visited.add(nextKey);

      //记住这个状态的来源
      parentKey[nextKey] = currentKey;
      parentMove[nextKey] = move;

      queue.add(next);
    }
  }

  // 无解
  return BfsResult(solution: [], explored: explored, generated: generated);
}

///将瓶子组转换为字符串
///
///- [bottles]：瓶子组
///
/// 从底到顶编码每瓶颜色，再排序瓶子编码并以竖线连接。
/// 瓶序互换后的状态共享同一个键。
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

/// 使用水排序规则求解，按最少倒水次数返回路径及统计。
BfsResult rBFS(List<Bottle> bottles) {
  return bfs(
    start: bottles,
    isGoal: isGoal,
    getPossibleMoves: getPossibleMoves,
    createNextStates: createNextStates,
    getKey: getKey,
  );
}

/// 通过 Flutter 的 `compute` 异步调用 [rBFS]。
/// 对局传入棋盘快照，并在使用结果前验证棋盘版本。
Future<BfsResult> runBFS({required List<Bottle> bottles}) async {
  final canSolve = await compute(rBFS, bottles);
  return canSolve;
}
