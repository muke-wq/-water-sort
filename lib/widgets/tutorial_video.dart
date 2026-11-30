import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:video_player/video_player.dart';

/// 加载应用内教程视频，提供播放、暂停和可拖动的进度条。
///
/// 组件持有播放器，并在销毁时释放它。
class TutorialVideo extends StatefulWidget {
  const TutorialVideo({super.key});

  @override
  State<TutorialVideo> createState() => _TutorialVideoState();
}

class _TutorialVideoState extends State<TutorialVideo> {
  late final VideoPlayerController controller;
  late final Future<void> initialized;

  @override
  void initState() {
    super.initState();

    controller = VideoPlayerController.asset('assets/videos/tutorial.mp4');

    initialized = controller.initialize().then((_) {
      controller.setLooping(true);
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: initialized,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text('视频加载失败');
        }

        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            AspectRatio(
              aspectRatio: controller.value.aspectRatio,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: VideoPlayer(controller),
              ),
            ),

            Row(
              children: [
                ValueListenableBuilder<VideoPlayerValue>(
                  valueListenable: controller,
                  builder: (context, value, child) {
                    return IconButton(
                      onPressed: () {
                        value.isPlaying
                            ? controller.pause()
                            : controller.play();
                      },
                      icon: value.isPlaying
                          ? SvgPicture.asset(
                              'assets/images/icons/pause.svg',
                              width: 24,
                              height: 24,
                            )
                          : SvgPicture.asset(
                              'assets/images/icons/play.svg',
                              width: 24,
                              height: 24,
                            ),
                    );
                  },
                ),

                Expanded(
                  child: VideoProgressIndicator(
                    controller,
                    allowScrubbing: true,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
