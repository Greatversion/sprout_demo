import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:sprout_for_toddler/popanimal.dart';
import 'package:sprout_for_toddler/scavenger.dart';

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
                Text('🎮', style: TextStyle(fontSize: 64)),
                const SizedBox(height: 8),
                Text('Choose a Game!',
                    style: TextStyle(
                        fontSize: 28,
                        letterSpacing: 1.35,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF386150),
                        fontFamily: 'Milkyway')),
                const SizedBox(height: 48),
                _GameButton(
                  emoji: '💥',
                  label: 'POP All Animals',
                  color: const Color(0xFFFF5964),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PopScreen()),
                  ),
                ),
                const SizedBox(height: 20),
                _GameButton(
                  emoji: '🔍',
                  label: 'Scavenger Hunt',
                  color: const Color(0xFF7540EE),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => ScavengerHuntScreen(camera: camera)),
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

class _GameButton extends StatelessWidget {
  final String emoji;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _GameButton({
    required this.emoji,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
                color: color.withValues(alpha: 0.4),
                blurRadius: 12,
                offset: const Offset(0, 6))
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 36)),
            const SizedBox(width: 12),
            Text(label,
                style: const TextStyle(
                    fontSize: 28,
                    letterSpacing: 1.35,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontFamily: 'Milkyway')),
          ],
        ),
      ),
    );
  }
}
