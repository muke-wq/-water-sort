import 'package:flutter/material.dart';
import 'package:game/models/bottle.dart';

///[height]水柱高
///[width]水柱宽
///[targetHeight]水柱目标高度
///[positioned]位置
class Water {
  double height;
  double width;
  //double angle = 0.0;

  double targetHeight;

  Offset positioned;

  //double bottom = 0.0;

  //double scale;

  Water({
    required this.height,
    required this.width,
    this.targetHeight = 0,
    this.positioned = Offset.zero,
    //this.scale = 1,
  });
}

///(未使用)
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
