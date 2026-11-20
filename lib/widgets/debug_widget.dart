import 'package:flutter/material.dart';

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

///调试色块
///- [side]：为真时使用左上角位置，为假时使用右下角位置。默认为真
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
