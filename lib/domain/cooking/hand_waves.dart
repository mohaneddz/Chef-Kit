import 'package:camera/camera.dart';
import 'package:chefkit/domain/cooking/wave_detector.dart';

/// Watches the front camera for a waving hand. Pictures stay on the phone and
/// none is saved.
abstract class HandWaves {
  /// False when there is no usable camera or permission was refused.
  Future<bool> start(void Function() onWave);

  Future<void> stop();
}

class CameraHandWaves implements HandWaves {
  CameraController? _camera;

  @override
  Future<bool> start(void Function() onWave) async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return false;
      final camera = CameraController(
        cameras.firstWhere(
          (camera) => camera.lensDirection == CameraLensDirection.front,
          orElse: () => cameras.first,
        ),
        ResolutionPreset.low,
        enableAudio: false,
      );
      _camera = camera;
      await camera.initialize();
      final detector = WaveDetector();
      await camera.startImageStream((image) {
        // The first plane is brightness on Android; a sample is enough.
        final bytes = image.planes.first.bytes;
        var sum = 0;
        var count = 0;
        for (var i = 0; i < bytes.length; i += 97) {
          sum += bytes[i];
          count++;
        }
        if (count > 0 && detector.add(sum / count, DateTime.now())) onWave();
      });
      return true;
    } on CameraException {
      await stop();
      return false;
    }
  }

  @override
  Future<void> stop() async {
    final camera = _camera;
    _camera = null;
    await camera?.dispose();
  }
}
