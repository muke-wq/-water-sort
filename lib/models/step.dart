import 'package:game/models/bottle.dart';

///步骤
///(存储已用步骤)
///- [from]：来源
///- [to]：目标
///- [quantity]：数量
///- [color]：颜色
class Step {
  int from;
  int to;
  int quantity;
  ColorType color;
  Step(this.from, this.to, this.quantity, this.color);
}