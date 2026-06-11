import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:sprout_for_toddler/views/home_page.dart';

late CameraDescription firstBackCamera;
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    final cameras = await availableCameras();
    firstBackCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );
  } catch (e) {
    debugPrint("Camera initialization error: $e");
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sprout for Toddler',
      theme: ThemeData(
        fontFamily: 'Milkyway',
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: HomePage(camera: firstBackCamera),
    );
  }
}
