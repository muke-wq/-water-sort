/// 某一选瓶或倒水阶段的说明。
class TutorialStep {
  /// 对局页在当前阶段显示的文案。
  final String message;
  final String? image;

  const TutorialStep({required this.message, this.image});
}

/// 单个关卡的教程配置。
///
/// 对局页按顺序读取 [steps] 的前三项，分别用于选择源瓶、
/// 选择目标瓶和倒水动画期间。
class LevelTutorial {
  final int levelId;
  final List<TutorialStep> steps;

  const LevelTutorial({required this.levelId, required this.steps});
}

/// 进入对局页时按关卡编号查询的教程。
final Map<int, LevelTutorial> tutorials = {
  1: LevelTutorial(
    levelId: 1,
    steps: [
      TutorialStep(message: '点击一个瓶子，选择水源。'),
      TutorialStep(message: '再选择一个目标瓶子。'),
      TutorialStep(message: '相同颜色的水可以倒在一起。'),
    ],
  ),
  2: LevelTutorial(
    levelId: 2,
    steps: [
      TutorialStep(message: '点击一个瓶子，选择水源。'),
      TutorialStep(message: '再选择一个目标瓶子。'),
      TutorialStep(message: '相同颜色的水可以倒在一起。'),
    ],
  ),
};
