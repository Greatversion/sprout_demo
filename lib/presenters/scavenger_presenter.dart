import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sprout_for_toddler/models/category.dart';
import 'package:sprout_for_toddler/services/audio_service.dart';
import 'package:sprout_for_toddler/services/camera_service.dart';
import 'package:sprout_for_toddler/services/ml_service.dart';

class ScavengerPresenter {
  final CameraService cameraService;
  final MlService mlService;
  final AudioService audioService;
  final VoidCallback onUpdate;
  final VoidCallback onMatchFound;
  final VoidCallback onRewardReady;

  final List<Category> categories = [
    Category(
      emoji: '🍎', name: 'Fruits', target: 5,
      color: const Color.fromARGB(255, 250, 0, 0),
      keywords: ['apple', 'banana', 'grape', 'orange', 'lemon', 'strawberry',
        'mango', 'pineapple', 'peach', 'pear', 'cherry', 'kiwi', 'plum',
        'watermelon', 'melon', 'berry', 'fruit', 'produce'],
    ),
    Category(
      emoji: '🐶', name: 'Animals', target: 5,
      color: const Color.fromARGB(255, 0, 253, 185),
      keywords: ['dog', 'cat', 'bird', 'horse', 'cow', 'fish', 'rabbit',
        'turtle', 'frog', 'animal', 'mammal', 'pet', 'insect', 'butterfly',
        'bee', 'bear', 'lion', 'tiger', 'elephant', 'monkey', 'duck', 'hen'],
    ),
    Category(
      emoji: '📺', name: 'Electronics', target: 5,
      color: Colors.pink,
      keywords: ['television', 'tv', 'laptop', 'computer', 'phone', 'tablet',
        'camera', 'radio', 'microwave', 'printer', 'speaker', 'headphone',
        'remote', 'keyboard', 'mouse', 'monitor', 'screen', 'charger',
        'electronic', 'device', 'appliance'],
    ),
  ];

  bool isProcessing = false;
  bool showCongo = false;
  String burstEmoji = '';
  String hintEmoji = '🔍';

  int get totalFound => categories.fold(0, (sum, c) => sum + c.found);
  int get totalTarget => categories.fold(0, (sum, c) => sum + c.target);

  ScavengerPresenter({
    required this.cameraService,
    required this.mlService,
    required this.audioService,
    required this.onUpdate,
    required this.onMatchFound,
    required this.onRewardReady,
  });

  void init() {
    audioService.startBgMusic();
  }

  Future<void> onCapturePressed() async {
    if (isProcessing || totalFound >= totalTarget) return;

    isProcessing = true;
    hintEmoji = '🤔';
    burstEmoji = '';
    onUpdate();

    try {
      final photo = await cameraService.takePicture();
      if (photo == null) {
        isProcessing = false;
        hintEmoji = '📷';
        onUpdate();
        return;
      }

      final labels = await mlService.analyzeImage(photo);

      String? matchedCat;
      for (var label in labels) {
        final text = label.label.toLowerCase();
        for (var cat in categories) {
          if (cat.found < cat.target &&
              cat.keywords.any((kw) => text.contains(kw))) {
            matchedCat = cat.name;
            break;
          }
        }
        if (matchedCat != null) break;
      }

      if (matchedCat != null) {
        final cat = categories.firstWhere((c) => c.name == matchedCat);
        cat.found++;
        audioService.playYay();
        burstEmoji = cat.emoji;
        showCongo = true;
        hintEmoji = '';
        onMatchFound();
        if (totalFound >= totalTarget) {
          audioService.stopBgMusic();
          Future.delayed(const Duration(seconds: 1), onRewardReady);
        }
      } else {
        hintEmoji = '🔍';
      }
      onUpdate();
    } catch (e) {
      hintEmoji = '📷';
      onUpdate();
    } finally {
      isProcessing = false;
      onUpdate();
    }
  }

  void resetGame() {
    for (var cat in categories) { cat.found = 0; }
    showCongo = false;
    burstEmoji = '';
    hintEmoji = '🔍';
    audioService.startBgLoop();
    onUpdate();
  }
}
