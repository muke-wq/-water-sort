import 'package:flutter/widgets.dart';
import 'package:game/layout/board_layout.dart';
import 'package:game/models/bottle.dart';
import 'dart:math' as math;

import 'package:game/widgets/bottle_widget.dart';

/// 用隐式动画渲染瓶体位置、旋转和倒水涉及的独立水块。
class AnimatedBottleWidget extends StatelessWidget {
  final Bottle bottle;
  final BottlePlacement placement;
  final bool selected;

  // 旋转角度
  final double angle;

  //水块属性
  final ColorType? movingColor;
  final int? movingBottomIndex;
  final int movingWater;
  final double? movingWaterHeight;

  //水柱
  final Widget? mouthStream;

  //final Widget?

  const AnimatedBottleWidget({
    super.key,
    required this.bottle,
    required this.placement,
    this.selected = false,
    this.angle = 0.0,
    this.movingBottomIndex,
    this.movingColor,
    this.movingWater = 0,
    this.movingWaterHeight,
    this.mouthStream,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedPositioned(
      curve: Curves.easeInOut,
      duration: const Duration(milliseconds: 300),
      left: placement.position.dx,
      top: placement.position.dy,
      width: placement.size.width,
      height: placement.size.height,
      child: RepaintBoundary(
        child: AnimatedRotation(
          duration: const Duration(milliseconds: 300),
          turns: angle / (2 * math.pi),
          child: FittedBox(
            fit: BoxFit.fill,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                BottleFrame(
                  child: BottleBody(
                    bottle: bottle,
                    movingColor: movingColor,
                    movingBottomIndex: movingBottomIndex,
                    movingWater: movingWater,
                    movingWaterHeight: movingWaterHeight,
                  ),
                ),

                if (mouthStream != null) mouthStream!,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
