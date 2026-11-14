import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:game/game/game_controller.dart';

const double bottleWaterWidth = 40;
const double bottleWaterHeight = 28;

//颜色种类
enum ColorType { red, blue, green, yellow, purple }

Color typeToColor(ColorType color) {
  switch (color) {
    case ColorType.red:
      return Colors.red;
    case ColorType.blue:
      return Colors.blue;
    case ColorType.green:
      return Colors.green;
    case ColorType.yellow:
      return Colors.yellow;
    case ColorType.purple:
      return Colors.purple;
  }
}

//瓶子
class Bottle {
  static const capacity = 4;
  List<ColorType> colors;
  bool transparent = false;
  Bottle(this.colors);

  Bottle copy() {
    return Bottle(List.from(colors));
  }
}

//复制瓶子组
List<Bottle> copyBottles(List<Bottle> source) {
  return source.map((bottle) => bottle.copy()).toList();
}

class OffsetConfig {
  static const double mouthOffsetX = 6.0;
  static const double mouthOffsetY = 8.0;

  static const double streamWidthOffset = -2;
}

///创建标准瓶子()
List<Bottle> generateBottles(int colorCount, int emptyCount) {
  List<Bottle> bottles = [];
  //给瓶子填色
  for (int i = 0; i < colorCount; i++) {
    ColorType color = ColorType.values[i % 4];
    bottles.add(Bottle([color, color, color, color]));
  }
  //创建空瓶
  for (int i = 0; i < emptyCount; i++) {
    bottles.add(Bottle([]));
  }
  return bottles;
}

///返回瓶子 [pour] 可向瓶子 [receive] 倒水的数量
///
/// 如果不能倒水：返回 0
///
/// - [pour]：倒水瓶子
/// - [receive]：接收瓶子
int pourWaterQuantity(Bottle pour, Bottle receive) {
  if (!canPourTo(pour, receive)) {
    return 0;
  }

  int count = countTopColor(pour);

  int space = Bottle.capacity - receive.colors.length; //剩余空间

  return count < space ? count : space; //可以倒的数量
}

///计算 瓶子[bottle] 表面相同颜色数量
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

/// 将颜料从 [pour] 瓶倒入 [receive] 瓶。
///
/// - [pour]：来源瓶子
/// - [receive]：目标瓶子
/// - [quantity]：可选，直接指定倒水数量
/// - [condition]：是否启用颜色判断，默认为 true (启用)
///
/// 返回本次倒水的数量；
/// 不启用颜色判断：若没有指定[quantity]，则默认倒一格颜料
///
/// 如果两个瓶子之间不能倒水，则返回 0
int pouringWater(
  Bottle pour,
  Bottle receive, {
  int? quantity,
  bool condition = true,
}) {
  if (condition == false) {
    quantity ??= 1;

    if (pour.colors.length < quantity ||
        Bottle.capacity - receive.colors.length < quantity) {
      return 0;
    }

    for (int i = 0; i < quantity; i++) {
      receive.colors.add(pour.colors.removeLast());
    }

    return quantity;
  }

  int moveCount = pourWaterQuantity(pour, receive);
  if (moveCount == 0) {
    return 0;
  }

  if (quantity != null) //如果有指定倒颜料数量
  {
    if (quantity > moveCount) {
      return 0;
    }

    for (int i = 0; i < quantity; i++) {
      receive.colors.add(pour.colors.removeLast());
    }
    return quantity;
  }

  for (int i = 0; i < moveCount; i++) {
    receive.colors.add(pour.colors.removeLast());
  }

  return moveCount;
}

//存排列数据
class ArrangementScheme {
  //每行的瓶子数量
  final List<int> rowCounts;

  //所需宽度
  final double gridWidth;

  //所需高度
  final double gridHeight;

  //缩放比例
  final double scale;

  //宽高比例匹配度
  final double aspectFit;

  //行分布均衡度
  final double rowBalance;

  ArrangementScheme({
    required List<int> rowCounts,
    required this.gridHeight,
    required this.gridWidth,
    required this.scale,
    required this.aspectFit,
    required this.rowBalance,
  }) : rowCounts = List<int>.unmodifiable(rowCounts);
}

//过程数据
class ArrangementSolver {
  //可用宽高
  final double availableWidth;
  final double availableHeight;
  //数量
  final int quantity;
  //瓶子宽高
  final double bottleWidth;
  final double bottleHeight;
  //瓶子间距
  final double horizontalGap;
  final double verticalGap;

  ArrangementSolver({
    required this.availableWidth,
    required this.availableHeight,
    required this.quantity,
    required this.bottleWidth,
    required this.bottleHeight,
    required this.horizontalGap,
    required this.verticalGap,
  });

  ArrangementScheme solve() {
    //可用空间宽高比
    final availableRatio = availableWidth / availableHeight;

    //筛选范围
    const double minAcceptableScale = 0.90;
    const double scaleTolerance = 0.02;

    // 根据棋盘宽高比计算动态权重
    final wideFactor = ((availableRatio - 1.2) / 0.6)
        .clamp(0.0, 1.0)
        .toDouble();

    final aspectWeight = 0.55 + 0.40 * wideFactor;

    final balanceWeight = 1.0 - aspectWeight;

    double calculateScore(ArrangementScheme scheme) {
      return scheme.aspectFit * aspectWeight +
          scheme.rowBalance * balanceWeight;
    }

    //当前可用排列
    List<ArrangementScheme> m = [];

    //枚举所有排列
    for (var i = 1; i <= quantity; i++) {
      final rows = (quantity / i).ceil();

      List<int> s = [];

      for (var j = 0; j < rows; j++) {
        final remaining = quantity - j * i;
        s.add(i < remaining ? i : remaining);
      }

      //计算排列的宽高
      final maxRow = s.length;

      final maxColumn = s.reduce((a, b) => a > b ? a : b);

      final gridHeight = maxRow * bottleHeight + (maxRow - 1) * verticalGap;

      final gridWidth =
          maxColumn * bottleWidth + (maxColumn - 1) * horizontalGap;

      //计算缩放比例
      final scale = math.min(
        1.0,
        math
            .min(availableWidth / gridWidth, availableHeight / gridHeight)
            .toDouble(),
      );

      //计算空间匹配度
      final gridRatio = gridWidth / gridHeight;

      final relativeRatio = gridRatio / availableRatio;

      final aspectFit = math.min(relativeRatio, 1 / relativeRatio).toDouble();

      //计算行分布均衡度
      final minCount = s.reduce((a, b) => a < b ? a : b);

      final maxCount = s.reduce((a, b) => a > b ? a : b);

      final rowBalance = minCount / maxCount;

      //创建类
      m.add(
        ArrangementScheme(
          rowCounts: s,
          gridHeight: gridHeight,
          gridWidth: gridWidth,
          scale: scale,
          aspectFit: aspectFit,
          rowBalance: rowBalance,
        ),
      );
    }

    // for (var e in m) {
    //   print(
    //     '布局:${e.rowCounts}, '
    //     '缩放:${e.scale.toStringAsFixed(3)}, '
    //     '匹配度:${e.aspectFit.toStringAsFixed(3)}, '
    //     '均衡度:${e.rowBalance.toStringAsFixed(3)}, '
    //     '综合评分:${calculateScore(e).toStringAsFixed(3)}',
    //   );
    // }

    // print(
    //   '棋盘比例:$availableRatio, '
    //   '匹配权重:$aspectWeight, '
    //   '均衡权重:$balanceWeight',
    // );

    //筛选缩小比例
    final comfortable = m.where((e) => e.scale >= minAcceptableScale).toList();

    List<ArrangementScheme> candidates;

    if (comfortable.isNotEmpty) {
      candidates = comfortable;
    } else {
      final bestScale = m.map((e) => e.scale).reduce(math.max); //筛选缩放比例最接近的

      candidates = m
          .where((e) => e.scale >= bestScale - scaleTolerance)
          .toList(); //寻找接近缩放比例的
    }

    candidates.sort((a, b) {
      // 优先比较综合评分
      final result = calculateScore(b).compareTo(calculateScore(a));

      if (result != 0) {
        return result;
      }

      // 评分相同，优先宽高匹配度
      final fitResult = b.aspectFit.compareTo(a.aspectFit);

      if (fitResult != 0) {
        return fitResult;
      }

      // 最后比较缩放比例
      return b.scale.compareTo(a.scale);
    });

    final bestScheme = candidates.first;

    // print(
    //   '最终选择,布局:${bestScheme.rowCounts},'
    //   '整体高:${bestScheme.gridHeight},'
    //   '整体宽:${bestScheme.gridWidth},'
    //   '宽高匹配度:${bestScheme.aspectFit},'
    //   '缩放比例:${bestScheme.scale}',
    // );

    return bestScheme;
  }
}

class BoardLayout {
  // 可用区域
  final double width;
  final double height;

  final int quantity;

  // 瓶子尺寸
  final double bottleWidth;
  final double bottleHeight;

  // 瓶子间距
  final double horizontalGap; //水平间距
  final double verticalGap; //垂直间距

  //选定的排列
  late final ArrangementScheme bestScheme = ArrangementSolver(
    availableWidth: width - bottleWidth,
    availableHeight: height - bottleHeight,
    quantity: quantity,
    bottleWidth: bottleWidth,
    bottleHeight: bottleHeight,
    horizontalGap: horizontalGap,
    verticalGap: verticalGap,
  ).solve();

  BoardLayout({
    required this.width,
    required this.height,
    required this.quantity,
    required this.bottleWidth,
    required this.bottleHeight,
    required this.horizontalGap,
    required this.verticalGap,
  }) {
    if (width <= 0 || height <= 0) {
      throw ArgumentError('棋盘宽高必须大于0');
    }

    if (!width.isFinite || !height.isFinite) {
      throw ArgumentError('棋盘尺寸必须是有限数值');
    }

    if (quantity <= 0) {
      throw ArgumentError.value(quantity, 'quantity', '瓶子数量必须大于零');
    }

    if (bottleWidth <= 0 || bottleHeight <= 0) {
      throw ArgumentError('瓶子宽高必须大于 0');
    }

    if (horizontalGap < 0 || verticalGap < 0) {
      throw ArgumentError('瓶子间距不能为负数');
    }
  }

  ///返回瓶子坐标
  Offset getBottlePosition(int index) {
    // 检查索引
    if (index < 0 || index >= quantity) {
      throw RangeError.range(index, 0, quantity - 1);
    }

    final scheme = bestScheme;

    if (scheme.rowCounts.isEmpty) {
      throw StateError('排列方案不能为空');
    }

    final scale = scheme.scale;

    // 计算整个排列区域的左上角
    final startX = (width - scheme.gridWidth * scale) / 2;

    final startY = (height - scheme.gridHeight * scale) / 2;

    // 计算缩放后的步长
    final horizontalPitch = (bottleWidth + horizontalGap) * scale;

    final verticalPitch = (bottleHeight + verticalGap) * scale;

    // 确定当前瓶子的行列
    int row = 0;
    int column = 0;
    int rowStart = 0;

    for (int i = 0; i < scheme.rowCounts.length; i++) {
      final count = scheme.rowCounts[i];

      if (index < rowStart + count) {
        row = i;
        column = index - rowStart;
        break;
      }

      rowStart += count;
    }

    // 计算当前行的水平居中偏移
    final maxColumns = scheme.rowCounts.reduce((a, b) => a > b ? a : b);

    final rowOffsetX =
        (maxColumns - scheme.rowCounts[row]) * horizontalPitch / 2;

    // 计算最终坐标
    final indexX = startX + rowOffsetX + column * horizontalPitch;

    final indexY = startY + row * verticalPitch;

    return Offset(indexX, indexY);
  }

  //
  BottlePlacement getBottlePlacement(int index) {
    final scheme = bestScheme;

    final position = getBottlePosition(index);

    return BottlePlacement(
      position: position,
      size: Size(bottleWidth * scheme.scale, bottleHeight * scheme.scale),
    );
  }
}

class BottlePlacement {
  // 瓶子左上角
  final Offset position;

  // 瓶子实际尺寸
  final Size size;

  const BottlePlacement({required this.position, required this.size});
}
