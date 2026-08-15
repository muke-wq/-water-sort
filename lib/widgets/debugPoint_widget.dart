import 'package:flutter/material.dart';

Widget debugPoint(Offset position,Color color) {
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
