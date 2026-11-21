import 'package:flutter/material.dart';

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
      return Colors.purpleAccent;
  }
}

/// 将关卡颜色编码 `r`、`b`、`g`、`y`、`p` 转换为 [ColorType]。
///
/// 其他输入会抛出 [ArgumentError]。
ColorType charToColorType(String str) {
  switch (str) {
    case 'r':
      return ColorType.red;
    case 'b':
      return ColorType.blue;
    case 'g':
      return ColorType.green;
    case 'y':
      return ColorType.yellow;
    case 'p':
      return ColorType.purple;
  }

  throw ArgumentError("非法的字符输入");
}

/// 将[ColorType]转换为关卡颜色编码 `r`、`b`、`g`、`y`、`p` 。
///
String colorTypeToChar(ColorType color) {
  switch (color) {
    case ColorType.red:
      return 'r';
    case ColorType.blue:
      return 'b';
    case ColorType.green:
      return 'g';
    case ColorType.yellow:
      return 'y';
    case ColorType.purple:
      return 'p';
  }
}

/// 容量为四格的瓶子，颜色按瓶底到瓶顶排列。
class Bottle {
  static const capacity = 4;
  List<ColorType> colors;
  bool transparent = false;
  Bottle(this.colors);

  /// 按瓶底到瓶顶的顺序，从单字符颜色编码解析瓶子。
  factory Bottle.fromJson(List<dynamic> json) {
    return Bottle(
      json.map<ColorType>((color) => charToColorType(color as String)).toList(),
    );
  }

  /// 按瓶底到瓶顶的顺序返回完整颜色枚举名。
  ///
  /// 重新用作关卡输入时须转换为 [Bottle.fromJson] 接受的单字符编码。
  List<String> toJson() {
    return colors.map<String>((color) => colorTypeToChar(color)).toList();
  }

  /// 复制颜色列表，副本采用默认可见状态。
  Bottle copy() {
    return Bottle(List.from(colors));
  }
}

///复制瓶子组
///- [source]：原瓶子
List<Bottle> copyBottles(List<Bottle> source) {
  return source.map((bottle) => bottle.copy()).toList();
}

/// 判断 [bottle] 是否为空或装满同一种颜色。
///
/// 对局页用返回值选择完成图标。此函数只读取瓶子。
bool isBottleFinished(Bottle bottle) {
  return bottle.colors.isEmpty ||
      bottle.colors.length == Bottle.capacity &&
          bottle.colors.every((color) => color == bottle.colors.first);
}

/// 判断瓶子 [pour] 能否向瓶子 [receive] 倒水
bool canPourTo(Bottle pour, Bottle receive) {
  if (pour.colors.isEmpty) {
    return false;
  }

  if (receive.colors.length == Bottle.capacity) {
    return false;
  }

  if (receive.colors.isEmpty) {
    return true;
  }

  return pour.colors.last == receive.colors.last;
}

///创建标准瓶子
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
