import 'package:flutter/material.dart';

class Category {
  final String emoji;
  final String name;
  final Color color;
  final List<String> keywords;
  final int target;
  int found;

  Category({
    required this.emoji,
    required this.name,
    required this.color,
    required this.keywords,
    required this.target,
    this.found = 0,
  });

  bool get complete => found >= target;
}
