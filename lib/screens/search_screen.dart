import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../models/recipe.dart';
import '../providers/app_state.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';
  int? _maxTimeMinutes;
  String? _difficulty;
  final Set<String> _selectedDiets = {};

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<Recipe> _applyFilters(List<Recipe> recipes) {
    final q = _query.trim().toLowerCase();
    return recipes.where((recipe) {
      if (_maxTimeMinutes != null &&
          recipe.totalTimeMinutes > _maxTimeMinutes!) {
        return false;
      }
      if (_difficulty != null && recipe.difficulty != _difficulty) {
        return false;
      }
      for (final tag in _selectedDiets) {
        if (!recipe.dietTags.contains(tag)) return false;
      }
      if (q.isEmpty) return true;

      if (recipe.title.matchesQuery(q)) return true;
      if (recipe.description.matchesQuery(q)) return true;
      if (recipe.category.toLowerCase().contains(q)) return true;
      for (final ing in recipe.ingredients) {
        if (ing.name.matchesQuery(q)) return true;
      }
      return false;
    }).toList();
  }

  void _clearFilters() {
    setState(() {
      _maxTimeMinutes = null;
      _difficulty = null;
      _selectedDiets.clear();
      _query = '';
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final s = AppStrings.of(context);
    final results = _applyFilters(state.visibleRecipes);
    final hasActiveFilters = _maxTimeMinutes != null ||
        _difficulty != null ||
        _selectedDiets.isNotEmpty ||
        _query.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('nav_search')),
        actions: [
          if (hasActiveFilters)
            TextButton(
              onPressed: _clearFilters,
              child: Text(s.t('clear_filters')),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              controller: _controller,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: s.t('search_hint'),
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _controller.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
            ),
          ),
          // Time & Difficulty row
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildTimeChip(s.t('any_time'), null),
                const SizedBox(width: 8),
                _buildTimeChip(s.t('under_15'), 15),
                const SizedBox(width: 8),
                _buildTimeChip(s.t('under_30'), 30),
                const SizedBox(width: 8),
                _buildTimeChip(s.t('under_60'), 60),
                const SizedBox(width: 12),
                for (final diff in Recipe.allDifficulties) ...[
                  ChoiceChip(
                    showCheckmark: false,
                    label: Text(s.t('diff_$diff')),
                    selected: _difficulty == diff,
                    selectedColor: AppTheme.accent,
                    labelStyle: TextStyle(
                      color: _difficulty == diff ? Colors.white : null,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    onSelected: (_) {
                      setState(() {
                        _difficulty = _difficulty == diff ? null : diff;
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Diet chips
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final tag in Recipe.allDietTags) ...[
                  FilterChip(
                    showCheckmark: false,
                    label: Text(s.t('diet_$tag')),
                    selected: _selectedDiets.contains(tag),
                    selectedColor: AppTheme.primary,
                    labelStyle: TextStyle(
                      color: _selectedDiets.contains(tag) ? Colors.white : null,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedDiets.add(tag);
                        } else {
                          _selectedDiets.remove(tag);
                        }
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: results.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 56,
                            color: Colors.grey.withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            s.t('no_recipes_found'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            s.t('search_tip'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: 0.78,
                    ),
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final recipe = results[index];
                      return RecipeCard(
                        recipe: recipe,
                        isCompact: true,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => RecipeDetailScreen(recipe: recipe),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeChip(String label, int? maxMinutes) {
    final selected = _maxTimeMinutes == maxMinutes;
    return ChoiceChip(
      showCheckmark: false,
      label: Text(label),
      selected: selected,
      selectedColor: AppTheme.primary,
      labelStyle: TextStyle(
        color: selected ? Colors.white : null,
        fontWeight: FontWeight.w600,
        fontSize: 12,
      ),
      onSelected: (_) => setState(() => _maxTimeMinutes = maxMinutes),
    );
  }
}
