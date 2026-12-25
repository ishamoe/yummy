import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../models/recipe.dart';
import '../providers/app_state.dart';
import '../widgets/filter_chips_bar.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCategory = 'all';

  String _greeting(AppStrings s) {
    final hour = DateTime.now().hour;
    if (hour < 12) return s.t('greeting_morning');
    if (hour < 17) return s.t('greeting_afternoon');
    return s.t('greeting_evening');
  }

  void _openRecipe(BuildContext context, Recipe recipe) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RecipeDetailScreen(recipe: recipe),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final s = AppStrings.of(context);
    final all = state.visibleRecipes;
    final filtered = _selectedCategory == 'all'
        ? all
        : all.where((r) => r.category == _selectedCategory).toList();
    final featured = state.featuredRecipe;
    final quick = state.quickRecipes;

    return Scaffold(
      body: SafeArea(
        child: state.isLoadingRecipes
            ? const Center(child: CircularProgressIndicator())
            : state.recipesError != null && all.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.cloud_off_rounded,
                            size: 56,
                            color: Colors.grey.withValues(alpha: 0.55),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            s.t('error_loading'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: state.refreshRecipes,
                            icon: const Icon(Icons.refresh_rounded),
                            label: Text(s.t('retry')),
                          ),
                        ],
                      ),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: state.refreshRecipes,
                    child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        s.t('app_name'),
                                        style: const TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.w900,
                                          color: AppTheme.primary,
                                          letterSpacing: -0.8,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: state.isFirebaseOnline
                                              ? AppTheme.accent
                                                  .withValues(alpha: 0.14)
                                              : Colors.amber
                                                  .withValues(alpha: 0.18),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          state.isFirebaseOnline
                                              ? 'LIVE'
                                              : 'DEMO',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            color: state.isFirebaseOnline
                                                ? AppTheme.accent
                                                : Colors.amber.shade800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${_greeting(s)} ${s.t('home_subtitle')}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.65),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Featured Hero Card
                    if (featured != null && _selectedCategory == 'all')
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.t('featured_today'),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                height: 220,
                                width: double.infinity,
                                child: RecipeCard(
                                  recipe: featured,
                                  onTap: () => _openRecipe(context, featured),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    // Category Chips
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 14, bottom: 8),
                        child: CategoryChipsBar(
                          selectedCategory: _selectedCategory,
                          onSelected: (cat) {
                            setState(() => _selectedCategory = cat);
                          },
                        ),
                      ),
                    ),
                    // Quick & Easy Horizontal Carousel
                    if (quick.isNotEmpty && _selectedCategory == 'all') ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                          child: Text(
                            s.t('quick_and_easy'),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height: 195,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: quick.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 12),
                            itemBuilder: (context, index) {
                              final recipe = quick[index];
                              return SizedBox(
                                width: 165,
                                child: RecipeCard(
                                  recipe: recipe,
                                  isCompact: true,
                                  onTap: () => _openRecipe(context, recipe),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                    // All Recipes Grid
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                        child: Text(
                          _selectedCategory == 'all'
                              ? s.t('all_recipes')
                              : s.t('cat_$_selectedCategory'),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    if (filtered.isEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Center(
                            child: Text(
                              s.t('no_recipes_found'),
                              style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.6),
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        sliver: SliverGrid(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final recipe = filtered[index];
                              return RecipeCard(
                                recipe: recipe,
                                isCompact: true,
                                onTap: () => _openRecipe(context, recipe),
                              );
                            },
                            childCount: filtered.length,
                          ),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 14,
                            crossAxisSpacing: 14,
                            childAspectRatio: 0.78,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
