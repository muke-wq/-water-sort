import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:game/animation/animated_bottle.dart';
import 'package:game/models/bottle.dart';
import 'package:game/pages/in_game_page.dart';

///计算结果
///-  [firstStreamHeight]：第一段水高度
///-  [secondStreamWidth]：第二段水宽度
///-  [secondStreamPosition]：第二段水位置
///-  [secondStreamHeight]：第二段水高度
///
///-  [jointPoint]：连接点
///-  [receiverSurface]：液面高度
class WaterFlowGeometry {
  final double firstStreamHeight;
  final double secondStreamWidth;
  final Offset secondStreamPosition;
  final double secondStreamHeight;

  final Offset jointPoint;
  final Offset receiverSurface;

  const WaterFlowGeometry({
    required this.firstStreamHeight,
    required this.secondStreamWidth,
    required this.secondStreamPosition,
    required this.secondStreamHeight,
    required this.jointPoint,
    required this.receiverSurface,
  });
}

/// 将随源瓶旋转的水柱与接收瓶上方的垂直水柱对齐。
class WaterGeometryCalculator {
  final AnimatedBottle from;
  final AnimatedBottle to;

  final double bottleWaterHeight;
  final double bottleWaterWidth;

  /// 源瓶所在侧，用于镜像计算两段水柱的接合位置。
  final PourSide side;

  const WaterGeometryCalculator({
    required this.from,
    required this.to,
    required this.bottleWaterHeight,
    required this.bottleWaterWidth,
    required this.side,
  });

  /// 计算两段水柱及接收瓶当前液面。
  ///
  /// 第一段高度使用源瓶局部坐标，第二段尺寸和位置使用棋盘坐标。
  /// 源瓶旋转角的正弦接近零时抛出 [StateError]。
  WaterFlowGeometry calculate() {
    // 目标缩放
    final targetScale = to.size.height / 120;

    // 第二段水柱宽度
    final secondWidth = (bottleWaterWidth / 2 - 10) * targetScale;

    // 第一段水柱高度
    final firstHeight = _calculateFirstStreamHeight(secondWidth: secondWidth,side: side);

    // 计算连接点在倒水瓶内部的坐标
    final localY =
        120 - (from.moveBottomIndex * bottleWaterHeight + 4) - firstHeight;

    final localX = side == PourSide.left ? 32.0 : 8.0;

    // 转换为全局坐标
    final jointPoint = _getRotatedBottlePoint(
      localPoint: Offset(localX, localY),
    );

    // 第二段水柱位置
    final secondPosition = Offset(
      jointPoint.dx - secondWidth / 2,
      jointPoint.dy,
    );

    // 接收瓶当前液面
    final surfaceY =
        to.position.dy +
        (4 + (Bottle.capacity - to.bottle.colors.length) * bottleWaterHeight) *
            targetScale;

    final receiverSurface = Offset(jointPoint.dx, surfaceY);

    // 第二段水柱目标高度
    final secondHeight = math.max(0.0, surfaceY - jointPoint.dy);

    return WaterFlowGeometry(
      firstStreamHeight: firstHeight,
      secondStreamWidth: secondWidth,
      secondStreamPosition: secondPosition,
      secondStreamHeight: secondHeight,
      jointPoint: jointPoint,
      receiverSurface: receiverSurface,
    );
  }

  /// 计算瓶子旋转后的全局坐标
  Offset _getRotatedBottlePoint({required Offset localPoint}) {
    //原来的瓶子尺寸
    const originalSize = Size(40, 120);

    //缩放比例
    final scaleX = from.size.width / originalSize.width;
    final scaleY = from.size.height / originalSize.height;

    final point = Offset(localPoint.dx * scaleX, localPoint.dy * scaleY);

    final center = Offset(from.size.width / 2, from.size.height / 2);

    final dx = point.dx - center.dx;
    final dy = point.dy - center.dy;

    final rotated = Offset(
      dx * math.cos(from.angle) - dy * math.sin(from.angle),
      dx * math.sin(from.angle) + dy * math.cos(from.angle),
    );

    return from.position + center + rotated;
  }

  /// 计算第一段水柱高度
  double _calculateFirstStreamHeight({
    required double secondWidth,
    required PourSide side,
  }) {
    final sourceScaleX = from.size.width / 40;
    final sourceScaleY = from.size.height / 120;

    final targetScale = to.size.height / 120;

    // 倒水瓶的瓶口 X 坐标
    final localX = side == PourSide.left ? 32.0 : 8.0;

    // 接水瓶的目标 X 坐标
    final targetX = side == PourSide.left
        ? to.position.dx + 4 * targetScale + secondWidth / 2
        : to.position.dx + to.size.width - 4 * targetScale - secondWidth / 2;

    final center = Offset(from.size.width / 2, from.size.height / 2);

    final actualX = localX * sourceScaleX;
    final dx = actualX - center.dx;

    final targetDx = targetX - from.position.dx - center.dx;

    final sinAngle = math.sin(from.angle);

    if (sinAngle.abs() < 0.000001) {
      throw StateError('倒水瓶旋转角度不能为零');
    }

    final actualY =
        center.dy + (dx * math.cos(from.angle) - targetDx) / sinAngle;

    final localY = actualY / sourceScaleY;

    final bottom = from.moveBottomIndex * bottleWaterHeight + 4;

    return 120 - bottom - localY;
  }
}
