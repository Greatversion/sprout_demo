import 'dart:ui';

class BubbleModel {
  final int id;
  final String emoji;
  final Color color;
  final double size;
  final double top;
  final double left;

  BubbleModel(
      {required this.id,
      required this.emoji,
      required this.color,
      required this.size,
      required this.top,
      required this.left});
}

class BurstAnimation {
  final int id;
  final double top;
  final double left;
  final double size;

  BurstAnimation(
      {required this.id,
      required this.top,
      required this.left,
      required this.size});
}
