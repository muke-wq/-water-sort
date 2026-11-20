import 'dart:math' as math;
import 'dart:ui';

///存排列数据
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

/// 根据可用空间和瓶子数量选择排列。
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

  /// 枚举列数，按缩放、宽高匹配度和行均衡度选择方案。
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

    return bestScheme;
  }
}

/// 计算各瓶在棋盘中的缩放尺寸和逐行居中的位置。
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
    availableWidth: width - bottleWidth /2,
    availableHeight: height - bottleHeight /2,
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

  /// 返回零基索引瓶子的左上角坐标，越界时抛出 [RangeError]。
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

  /// 返回指定瓶子的位置和缩放后尺寸。
  BottlePlacement getBottlePlacement(int index) {
    final scheme = bestScheme;

    final position = getBottlePosition(index);

    return BottlePlacement(
      position: position,
      size: Size(bottleWidth * scheme.scale, bottleHeight * scheme.scale),
    );
  }
}

/// 棋盘坐标中的瓶子左上角和渲染尺寸。
class BottlePlacement {
  // 瓶子左上角
  final Offset position;

  // 瓶子实际尺寸
  final Size size;

  const BottlePlacement({required this.position, required this.size});
}
