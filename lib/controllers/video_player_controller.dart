import 'dart:io';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart' as video_player;

class VideoController extends GetxController {
  final Map<String, video_player.VideoPlayerController> _controllers = {};
  final Map<String, bool> _initialized = {};

  Future<void> initializeVideo(String videoPath) async {
    if (_initialized[videoPath] == true) return;

    try {
      final file = File(videoPath);
      if (await file.exists()) {
        final controller = video_player.VideoPlayerController.file(file);
        await controller.initialize();
        _controllers[videoPath] = controller;
        _initialized[videoPath] = true;
        update();
      }
    } catch (e) {
      // Error initializing video, ignore
    }
  }

  video_player.VideoPlayerController? getController(String videoPath) {
    return _controllers[videoPath];
  }

  bool isInitialized(String videoPath) {
    return _initialized[videoPath] == true;
  }

  void togglePlayPause(String videoPath) {
    final controller = _controllers[videoPath];
    if (controller != null) {
      if (controller.value.isPlaying) {
        controller.pause();
      } else {
        controller.play();
      }
      update();
    }
  }

  @override
  void onClose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    _controllers.clear();
    _initialized.clear();
    super.onClose();
  }
}

