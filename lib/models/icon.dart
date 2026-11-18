/// 瓶子完成图标的基础尺寸及它与瓶体之间的间距。
///
/// [width] 和 [height] 默认采用 [size]，可在构造时分别指定。
class IconProperties {
  double width;
  double height;

  double size;
  double gap;

  double scale;

  IconProperties({
    required this.size,
    required this.gap,
    this.scale = 1,
    double? iconWidth,
    double? iconHeight,
  }) : width = iconWidth ?? size,
       height = iconHeight ?? size;
}
