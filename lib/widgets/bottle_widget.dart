import 'package:flutter/material.dart';
import 'package:game/models/bottle.dart';

const double bottleWaterWidth = 40;
const double bottleWaterHeight = 28;

///静态水瓶
class BottleWidget extends StatelessWidget {
  final Bottle bottle;
  final bool selected;

  const BottleWidget({super.key, required this.bottle, this.selected = false});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 200),
      transform: selected
          ? Matrix4.translationValues(0, -15, 0)
          : Matrix4.identity(),
      child: BottleFrame(
        selected: selected,
        transparent: bottle.transparent,
        child: BottleBody(bottle: bottle),
      ),
    );
  }
}

///瓶子
class BottleFrame extends StatelessWidget {
  final Widget child;
  final bool selected;
  final bool transparent;

  const BottleFrame({
    super.key,
    required this.child,
    this.selected = false,
    this.transparent = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 120,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        border: Border.all(
          width: 2,
          color: transparent
              ? Colors.transparent
              : selected
              ? Colors.amber
              : Colors.black,
        ),
      ),
      child: child,
    );
  }
}

///水块
class BottleBody extends StatelessWidget {
  final Bottle bottle;

  // 独立水块的属性
  final ColorType? movingColor;
  final int? movingBottomIndex;
  final int movingWater;
  final double? movingWaterHeight;

  const BottleBody({
    super.key,
    required this.bottle,
    this.movingColor,
    this.movingBottomIndex,
    this.movingWater = 0,
    this.movingWaterHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 普通水块
        ...bottle.colors.asMap().entries.map((entry) {
          final index = entry.key;

          return Positioned(
            bottom: index * bottleWaterHeight,
            child: Container(
              width: bottleWaterWidth,
              height: bottleWaterHeight,
              color: bottle.transparent
                  ? Colors.transparent
                  : typeToColor(entry.value),
            ),
          );
        }),

        // 独立动画水块
        if (movingColor != null &&
            movingBottomIndex != null &&
            movingWaterHeight != null)
          Positioned(
            bottom: movingBottomIndex! * bottleWaterHeight,
            child: SizedBox(
              width: bottleWaterWidth,
              height: movingWater * bottleWaterHeight,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: bottleWaterWidth,
                  height: movingWaterHeight,
                  color: bottle.transparent
                      ? Colors.transparent
                      : typeToColor(movingColor!),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
