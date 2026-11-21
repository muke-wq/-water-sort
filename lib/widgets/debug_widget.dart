import 'package:flutter/material.dart';

/// 返回以 [position] 为圆心的调试定位点。
Widget debugPoint(Offset position, Color color) {
  return Positioned(
    left: position.dx - 4,
    top: position.dy - 4,
    child: Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ),
  );
}

/// 返回指定尺寸和颜色的调试色块。
///
/// [side] 为真时从左上边距定位，否则从右下边距定位。
Widget debugContainer(
  Offset position,
  Size size,
  Color color, [
  bool side = true,
]) {
  return Positioned(
    left: side ? position.dx : null,
    top: side ? position.dy : null,
    right: side ? null : position.dx,
    bottom: side ? null : position.dy,
    child: Container(
      width: size.width,
      height: size.height,
      decoration: BoxDecoration(color: color),
    ),
  );
}
