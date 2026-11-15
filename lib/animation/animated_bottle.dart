import 'dart:ui';
import 'package:game/models/bottle.dart';

/// 持有动画使用的瓶子副本、棋盘位置和独立水块状态。
///
///- [bottle]瓶子类
///- [position]瓶子左上角坐标
///- [angle]瓶子旋转角度
///- [size]瓶子大小
///- [moveColor]参与动画的颜料块颜色
///- [moveWater]参与动画的颜料块数量
///- [moveWaterHeight]参与动画的颜料块高度
///- [moveBottomIndex]参与动画颜料块最下方颜料块的下标
class AnimatedBottle {
  Bottle bottle;
  Offset position;
  Size size;
  double angle;
  ColorType moveColor;
  int moveWater;
  double moveWaterHeight;
  int moveBottomIndex;
  AnimatedBottle({
    required this.bottle,
    required this.position,
    required this.size,
    this.angle = 0.0,
    required this.moveColor,
    required this.moveWater,
    required this.moveWaterHeight,
    required this.moveBottomIndex,
  });
}