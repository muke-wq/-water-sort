import 'package:flutter/material.dart';



//颜色种类
enum ColorType { red, blue, green, yellow }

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