import 'package:camera/camera.dart';

class CameraService {
  CameraController? _controller;
  bool _ready = false;

  CameraController? get controller => _controller;
  bool get isReady => _ready;

  Future<void> initCamera(CameraDescription camera) async {
    final ctrl = CameraController(
      camera,
      ResolutionPreset.medium,
      enableAudio: false,
    );
    await ctrl.initialize();
    _controller = ctrl;
    _ready = true;
  }

  void pausePreview() {
    try { _controller?.pausePreview(); } catch (_) {}
  }

  void resumePreview() {
    try { _controller?.resumePreview(); } catch (_) {}
  }

  Future<XFile?> takePicture() async {
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized) return null;
    return ctrl.takePicture();
  }

  void dispose() {
    try { _controller?.dispose(); } catch (_) {}
    _controller = null;
    _ready = false;
  }
}
