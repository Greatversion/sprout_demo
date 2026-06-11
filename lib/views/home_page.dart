import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:sprout_for_toddler/views/balloon_page.dart';
import 'package:sprout_for_toddler/views/scavenger_page.dart';
import 'package:sprout_for_toddler/views/widgets/game_button.dart';

class HomePage extends StatelessWidget {
  final CameraDescription camera;
  const HomePage({super.key, required this.camera});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF6E5),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🎮', style: TextStyle(fontSize: 64)),
                const SizedBox(height: 8),
                const Text('Choose a Game!',
                    style: TextStyle(
                        fontSize: 28,
                        letterSpacing: 1.35,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF386150),
                        fontFamily: 'Milkyway')),
                const SizedBox(height: 48),
                GameButton(
                  emoji: '💥',
                  label: 'POP All Animals',
                  color: const Color(0xFFFF5964),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BalloonPage()),
                  ),
                ),
                const SizedBox(height: 20),
                GameButton(
                  emoji: '🔍',
                  label: 'Scavenger Hunt',
                  color: const Color(0xFF7540EE),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => ScavengerPage(camera: camera)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
