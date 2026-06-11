import 'package:flutter/material.dart';
import 'package:sprout_for_toddler/models/category.dart';

class CategoryCard extends StatelessWidget {
  final Category category;
  const CategoryCard({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final cat = category;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3.5),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: cat.color.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cat.color.withValues(alpha: 0.4), width: 2),
      ),
      child: Row(
        children: [
          Text(cat.emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(cat.name,
                    style: const TextStyle(
                        letterSpacing: 1.5,
                        fontSize: 21,
                        fontWeight: FontWeight.w400,
                        color: Colors.white)),
                const SizedBox(height: 4),
                Row(
                  children: List.generate(cat.target, (i) {
                    final filled = i < cat.found;
                    return Container(
                      margin: const EdgeInsets.only(right: 6),
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: filled ? cat.color : Colors.transparent,
                        border: Border.all(color: Colors.white, width: 2.5),
                      ),
                      child: filled
                          ? const Icon(Icons.circle,
                              size: 14, color: Colors.yellowAccent)
                          : null,
                    );
                  }),
                ),
              ],
            ),
          ),
          Text('${cat.found}/${cat.target}',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: cat.color)),
        ],
      ),
    );
  }
}
