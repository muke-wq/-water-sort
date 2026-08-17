import 'package:flutter/material.dart';
import 'package:game/models/bottle.dart';

const double bottleWaterWidth = 40;
const double bottleWaterHeight = 28;


class BottleWidget extends StatelessWidget {
  final Bottle bottle;
  final bool selected;
  //final bool transparent;

  const BottleWidget({super.key, required this.bottle, this.selected = false});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 200),
      transform: selected
          ? Matrix4.translationValues(0, -15, 0)
          : Matrix4.identity(),
      child: Container(
        padding: EdgeInsets.all(2),
        decoration: BoxDecoration(
          border: Border.all(
            width: selected ? 4 : 2,
            color: bottle.transparent ? Colors.transparent : (selected ? Colors.amber : Colors.black),
          ),
        ),
        width: 40,
        height: selected ? 124 : 120,
        child: Column(
          children: [
            ...List.generate(
              4 - bottle.colors.length,
              (index) => const SizedBox(
                width: bottleWaterWidth,
                height: bottleWaterHeight,
              ),
            ),

            ...bottle.colors.reversed.map(
              (color) => Container(
                width: bottleWaterWidth,
                height: bottleWaterHeight,
                color: bottle.transparent ? Colors.transparent : typeToColor(color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
