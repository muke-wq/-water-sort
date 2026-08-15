import 'package:flutter/material.dart';
import 'package:game/models/bottle.dart';

class Water {
  double height;
  double width;
  double angle = 0.0;

  Offset positioned = Offset.zero;

  double bottom = 0.0;

  Water(this.height, this.width);
}

class PaintStreamWidget extends StatelessWidget {
  final double widgetHeight;
  final double widgetWidth;
  final ColorType color;

  const PaintStreamWidget({
    super.key,
    required this.color,
    this.widgetHeight = 28,
    this.widgetWidth = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widgetWidth,
      height: widgetHeight,
      color: typeToColor(color),
    );
  }
}