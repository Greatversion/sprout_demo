import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sprout_for_toddler/models/ballon_model.dart';

class BalloonPresenter {
  final List<BubbleModel> _bubbles = [];
  final List<BurstAnimation> _bursts = [];
  final List<String> _animals = [
    '🐱', '🐶', '🦊', '🦁', '🐸', '🦄', '🐼', '🐰', '🐨', '🦉'
  ];
  final List<String> _fruits = ['🍎', '🍌', '🍊', '🍇', '🍓', '🍉', '🍑', '🍒'];
  final List<String> _vehicles = ['🚗', '🚕', '🚌', '🏎️', '🚓', '🚑', '✈️', '🚀'];
  final List<Color> _colors = [
    Colors.redAccent, Colors.blueAccent, Colors.green,
    Colors.purpleAccent, Colors.orangeAccent,
  ];

  List<String> get _allEmojis => [..._animals, ..._fruits, ..._vehicles];

  Timer? _gameTimer;

  List<BubbleModel> get bubbles => List.unmodifiable(_bubbles);
  List<BurstAnimation> get bursts => List.unmodifiable(_bursts);
  bool gameOver = false;
  int score = 0;
  int remainingSeconds = 60;
  int bgIndex = 0;
  double screenWidth = 400;
  double screenHeight = 800;
  double headerBottom = 150;

  final VoidCallback onUpdate;
  final VoidCallback onGameOverSound;

  BalloonPresenter({
    required this.onUpdate,
    required this.onGameOverSound,
  });

  String get timeDisplay {
    final min = remainingSeconds ~/ 60;
    final sec = remainingSeconds % 60;
    return '${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  void startGame() {
    gameOver = false;
    score = 0;
    remainingSeconds = 60;
    _bubbles.clear();
    _bursts.clear();
    _gameTimer?.cancel();
    for (int i = 0; i < 15; i++) {
      _spawnBubble();
    }
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds <= 0) {
        timer.cancel();
        gameOver = true;
        onGameOverSound();
        onUpdate();
      } else {
        remainingSeconds--;
        onUpdate();
      }
    });
    onUpdate();
  }

  void _spawnBubble() {
    if (gameOver) return;
    final random = Random();
    _bubbles.add(BubbleModel(
      id: DateTime.now().microsecondsSinceEpoch + random.nextInt(1000),
      emoji: _allEmojis[random.nextInt(_allEmojis.length)],
      color: _colors[random.nextInt(_colors.length)],
      size: random.nextDouble() * 40 + 90,
      top: random.nextDouble() * (screenHeight - headerBottom - 40) + headerBottom,
      left: random.nextDouble() * (screenWidth - 80) + 5,
    ));
  }

  void popBubble(BubbleModel bubble) {
    if (gameOver) return;
    HapticFeedback.lightImpact();
    final bool isAnimal = _animals.contains(bubble.emoji);
    if (isAnimal) score++;
    _bubbles.removeWhere((b) => b.id == bubble.id);
    _bursts.add(BurstAnimation(
      id: bubble.id,
      top: bubble.top,
      left: bubble.left,
      size: bubble.size,
    ));
    Future.delayed(const Duration(milliseconds: 800), () {
      _bursts.removeWhere((b) => b.id == bubble.id);
      onUpdate();
    });
    _spawnBubble();
    onUpdate();
  }

  void toggleBackground() {
    bgIndex = bgIndex == 0 ? 1 : 0;
    onUpdate();
  }

  void updateDimensions(double w, double h, double header) {
    screenWidth = w;
    screenHeight = h;
    headerBottom = header;
  }

  void cancelTimer() {
    _gameTimer?.cancel();
  }

  void dispose() {
    _gameTimer?.cancel();
  }
}
