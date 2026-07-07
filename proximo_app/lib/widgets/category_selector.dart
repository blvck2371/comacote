import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/place_category.dart';
import '../theme/app_theme.dart';
import 'bouncy.dart';

/// Barre horizontale de catégories avec pastilles animées :
/// apparition en cascade, sélection avec transition de couleur élastique.
class CategorySelector extends StatelessWidget {
  const CategorySelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final PlaceCategory selected;
  final ValueChanged<PlaceCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 96,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: PlaceCategory.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final category = PlaceCategory.values[index];
          final isSelected = category == selected;

          return Bouncy(
            onTap: () => onSelected(category),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutBack,
              width: 86,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? category.color : AppTheme.surface,
                borderRadius: BorderRadius.circular(22),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: category.color.withValues(alpha: 0.42),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ]
                    : AppTheme.softShadow,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedScale(
                    scale: isSelected ? 1.25 : 1,
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.elasticOut,
                    child: Text(
                      category.emoji,
                      style: const TextStyle(fontSize: 26),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    category.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white : AppTheme.inkSoft,
                        ),
                  ),
                ],
              ),
            ),
          )
              .animate(delay: Duration(milliseconds: 40 * index))
              .fadeIn(duration: 300.ms)
              .slideX(begin: 0.4, curve: Curves.easeOutCubic);
        },
      ),
    );
  }
}
