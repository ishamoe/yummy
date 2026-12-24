import 'package:flutter/material.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../models/recipe.dart';

class CategoryChipsBar extends StatelessWidget {
  final String selectedCategory;
  final ValueChanged<String> onSelected;

  const CategoryChipsBar({
    super.key,
    required this.selectedCategory,
    required this.onSelected,
  });

  static const Map<String, String> _categoryEmojis = {
    'all': '✨',
    'moroccan': '🥘',
    'breakfast': '🥞',
    'lunch': '🥗',
    'dinner': '🍝',
    'dessert': '🍫',
    'snack': '🥪',
    'drink': '🍵',
  };

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final items = ['all', ...Recipe.allCategories];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final key = items[index];
          final selected = selectedCategory == key;
          final emoji = _categoryEmojis[key] ?? '';
          return ChoiceChip(
            selected: selected,
            showCheckmark: false,
            label: Text('$emoji ${s.t('cat_$key')}'),
            labelStyle: TextStyle(
              color: selected ? Colors.white : null,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
            selectedColor: AppTheme.primary,
            onSelected: (_) => onSelected(key),
          );
        },
      ),
    );
  }
}
