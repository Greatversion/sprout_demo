import 'package:camera/camera.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';

class MlService {
  late final ImageLabeler _labeler;

  MlService() {
    _labeler = ImageLabeler(options: ImageLabelerOptions());
  }

  Future<List<ImageLabel>> analyzeImage(XFile photo) async {
    final inputImage = InputImage.fromFilePath(photo.path);
    return _labeler.processImage(inputImage);
  }

  void close() {
    try { _labeler.close(); } catch (_) {}
  }
}
