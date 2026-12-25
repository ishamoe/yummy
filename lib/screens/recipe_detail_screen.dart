import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/unit_converter.dart';
import '../models/recipe.dart';
import '../providers/app_state.dart';
import 'cooking_mode_screen.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;

  const RecipeDetailScreen({super.key, required this.recipe});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  late int _servings;
  final Set<int> _checkedIngredients = {};
  final Map<int, String> _unitOverrides = {};
  bool _showFullRecipeNutrition = false;

  @override
  void initState() {
    super.initState();
    _servings = widget.recipe.servings > 0 ? widget.recipe.servings : 1;
  }

  Future<void> _openVideo(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _showUnitConverterSheet(
    BuildContext context,
    int index,
    RecipeIngredient ingredient,
    bool useMetric,
    double scaleFactor,
  ) async {
    final s = AppStrings.of(context);
    final state = context.read<AppState>();
    final qty = ingredient.resolveQuantity(
      useMetric: useMetric,
      scaleFactor: scaleFactor,
    );
    if (qty == null || qty.unit.isEmpty) return;

    final options = UnitConverter.compatibleUnits(qty.unit);
    if (options.isEmpty) return;

    final chosen = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${s.t('convert_unit')} — ${ingredient.name.forLocale(state.localeCode)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    showCheckmark: false,
                    label: Text(s.t('default_unit')),
                    selected: !_unitOverrides.containsKey(index),
                    selectedColor: AppTheme.primary,
                    labelStyle: TextStyle(
                      color: !_unitOverrides.containsKey(index)
                          ? Colors.white
                          : null,
                    ),
                    onSelected: (_) => Navigator.of(ctx).pop(''),
                  ),
                  for (final unit in options)
                    ChoiceChip(
                      showCheckmark: false,
                      label: Text(
                        _formatConvertedChip(
                          ingredient,
                          useMetric,
                          scaleFactor,
                          unit,
                        ),
                      ),
                      selected: _unitOverrides[index] == unit,
                      selectedColor: AppTheme.accent,
                      labelStyle: TextStyle(
                        color:
                            _unitOverrides[index] == unit ? Colors.white : null,
                        fontWeight: FontWeight.w700,
                      ),
                      onSelected: (_) => Navigator.of(ctx).pop(unit),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (chosen == null) return;
    setState(() {
      if (chosen.isEmpty) {
        _unitOverrides.remove(index);
      } else {
        _unitOverrides[index] = chosen;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final s = AppStrings.of(context);
    final recipe = widget.recipe;
    final isFav = state.isFavorite(recipe.id);
    final baseServings = recipe.servings > 0 ? recipe.servings : 1;
    final scaleFactor = _servings / baseServings;

    final formattedIngredients = List<String>.generate(
      recipe.ingredients.length,
      (i) => recipe.ingredients[i].format(
        languageCode: state.localeCode,
        useMetric: state.useMetric,
        scaleFactor: scaleFactor,
        unitOverride: _unitOverrides[i],
      ),
    );

    final nutrition = recipe.nutrition;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: AppTheme.primary,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black.withValues(alpha: 0.38),
                ),
                onPressed: () => state.toggleFavorite(recipe.id),
                icon: Icon(
                  isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFav ? AppTheme.primary : Colors.white,
                ),
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (recipe.imageUrl.isNotEmpty)
                    CachedNetworkImage(
                      imageUrl: recipe.imageUrl,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => Container(
                        color: AppTheme.primary.withValues(alpha: 0.25),
                        child: const Icon(
                          Icons.restaurant_rounded,
                          size: 64,
                          color: Colors.white,
                        ),
                      ),
                    )
                  else
                    Container(
                      color: AppTheme.primary.withValues(alpha: 0.25),
                      child: const Icon(
                        Icons.restaurant_rounded,
                        size: 64,
                        color: Colors.white,
                      ),
                    ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.25),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.5),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title.forLocale(state.localeCode),
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    recipe.description.forLocale(state.localeCode),
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.45,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.72),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _PillBadge(
                        label: s.t('cat_${recipe.category}'),
                        color: AppTheme.primary,
                      ),
                      _PillBadge(
                        label: s.t('cuisine_${recipe.cuisine}'),
                        color: Colors.deepOrange,
                      ),
                      _PillBadge(
                        label: s.t('diff_${recipe.difficulty}'),
                        color: AppTheme.accent,
                      ),
                      for (final tag in recipe.dietTags)
                        _PillBadge(
                          label: s.t('diet_$tag'),
                          color: Colors.blueGrey,
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  // Time stats card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 12,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _StatTile(
                            label: s.t('prep'),
                            value: '${recipe.prepTimeMinutes} ${s.t('min')}',
                            icon: Icons.timer_outlined,
                          ),
                          _StatTile(
                            label: s.t('cook'),
                            value: '${recipe.cookTimeMinutes} ${s.t('min')}',
                            icon: Icons.local_fire_department_outlined,
                          ),
                          _StatTile(
                            label: s.t('total'),
                            value: '${recipe.totalTimeMinutes} ${s.t('min')}',
                            icon: Icons.schedule_rounded,
                          ),
                          if (nutrition != null && nutrition.calories > 0)
                            _StatTile(
                              label: s.t('kcal'),
                              value: '${nutrition.calories}',
                              icon: Icons.bolt_rounded,
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (recipe.videoUrl.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => _openVideo(recipe.videoUrl),
                      icon: const Icon(Icons.play_circle_outline_rounded),
                      label: Text(s.t('watch_video')),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ],
                  // Nutrition Card (Per Serving / Full Recipe)
                  if (nutrition != null && nutrition.hasData) ...[
                    const SizedBox(height: 22),
                    _NutritionCard(
                      nutrition: _showFullRecipeNutrition
                          ? nutrition.scaled(_servings.toDouble())
                          : nutrition,
                      showFull: _showFullRecipeNutrition,
                      onToggleMode: (full) {
                        setState(() => _showFullRecipeNutrition = full);
                      },
                    ),
                  ],
                  const SizedBox(height: 22),
                  // Ingredients Header + Unit Toggle + Servings
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        s.t('ingredients'),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SegmentedButton<bool>(
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment(
                              value: true, label: Text(s.t('metric'))),
                          ButtonSegment(value: false, label: Text(s.t('us'))),
                        ],
                        selected: {state.useMetric},
                        onSelectionChanged: (sel) {
                          setState(() => _unitOverrides.clear());
                          state.setUseMetric(sel.first);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        s.t('servings'),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      IconButton.outlined(
                        onPressed: _servings > 1
                            ? () => setState(() => _servings--)
                            : null,
                        icon: const Icon(Icons.remove_rounded, size: 18),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Text(
                          '$_servings',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton.outlined(
                        onPressed: _servings < 24
                            ? () => setState(() => _servings++)
                            : null,
                        icon: const Icon(Icons.add_rounded, size: 18),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.t('tap_to_convert'),
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.55),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Column(
                      children: [
                        for (var i = 0; i < formattedIngredients.length; i++)
                          ListTile(
                            leading: Checkbox(
                              value: _checkedIngredients.contains(i),
                              activeColor: AppTheme.primary,
                              onChanged: (checked) {
                                setState(() {
                                  if (checked == true) {
                                    _checkedIngredients.add(i);
                                  } else {
                                    _checkedIngredients.remove(i);
                                  }
                                });
                              },
                            ),
                            title: Text(
                              formattedIngredients[i],
                              style: TextStyle(
                                decoration: _checkedIngredients.contains(i)
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            trailing: _hasConvertibleUnit(
                              recipe.ingredients[i],
                              state.useMetric,
                              scaleFactor,
                            )
                                ? IconButton(
                                    tooltip: s.t('convert_unit'),
                                    icon: Icon(
                                      Icons.swap_horiz_rounded,
                                      size: 20,
                                      color: _unitOverrides.containsKey(i)
                                          ? AppTheme.accent
                                          : Colors.grey,
                                    ),
                                    onPressed: () => _showUnitConverterSheet(
                                      context,
                                      i,
                                      recipe.ingredients[i],
                                      state.useMetric,
                                      scaleFactor,
                                    ),
                                  )
                                : null,
                            onTap: () => _showUnitConverterSheet(
                              context,
                              i,
                              recipe.ingredients[i],
                              state.useMetric,
                              scaleFactor,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await state.addIngredientsToShoppingList(
                        formattedIngredients,
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(s.t('added_to_shopping'))),
                        );
                      }
                    },
                    icon: const Icon(Icons.add_shopping_cart_rounded),
                    label: Text(s.t('add_to_shopping')),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    s.t('steps'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (var i = 0; i < recipe.steps.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor: AppTheme.primary,
                                child: Text(
                                  '${i + 1}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (recipe.steps[i].title != null &&
                                        recipe.steps[i].title!
                                            .forLocale(state.localeCode)
                                            .isNotEmpty) ...[
                                      Text(
                                        recipe.steps[i].title!
                                            .forLocale(state.localeCode),
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                    ],
                                    Text(
                                      recipe.steps[i].instruction
                                          .forLocale(state.localeCode),
                                      style: const TextStyle(
                                        fontSize: 15,
                                        height: 1.45,
                                      ),
                                    ),
                                    if (recipe.steps[i].timerMinutes != null &&
                                        recipe.steps[i].timerMinutes! > 0) ...[
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.alarm_rounded,
                                            size: 15,
                                            color: AppTheme.accent,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${recipe.steps[i].timerMinutes} ${s.t('min')}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: AppTheme.accent,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: ElevatedButton.icon(
            onPressed: recipe.steps.isEmpty
                ? null
                : () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CookingModeScreen(recipe: recipe),
                      ),
                    ),
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(s.t('start_cooking')),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 54),
            ),
          ),
        ),
      ),
    );
  }

  bool _hasConvertibleUnit(
    RecipeIngredient ingredient,
    bool useMetric,
    double scaleFactor,
  ) {
    final qty = ingredient.resolveQuantity(
      useMetric: useMetric,
      scaleFactor: scaleFactor,
    );
    if (qty == null || qty.unit.isEmpty) return false;
    return UnitConverter.compatibleUnits(qty.unit).isNotEmpty;
  }

  String _formatConvertedChip(
    RecipeIngredient ingredient,
    bool useMetric,
    double scaleFactor,
    String targetUnit,
  ) {
    final qty = ingredient.resolveQuantity(
      useMetric: useMetric,
      scaleFactor: scaleFactor,
      unitOverride: targetUnit,
    );
    if (qty == null) return targetUnit;
    final useFractions = !useMetric ||
        targetUnit == 'cup' ||
        targetUnit == 'tbsp' ||
        targetUnit == 'tsp';
    return '${UnitConverter.formatAmount(qty.amount, useFractions: useFractions)} ${qty.unit}';
  }
}

class _NutritionCard extends StatelessWidget {
  final NutritionInfo nutrition;
  final bool showFull;
  final ValueChanged<bool> onToggleMode;

  const _NutritionCard({
    required this.nutrition,
    required this.showFull,
    required this.onToggleMode,
  });

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final totalMacros =
        nutrition.proteinG + nutrition.carbsG + nutrition.fatG;
    final denom = totalMacros > 0 ? totalMacros : 1.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  s.t('nutrition'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: false,
                      label: Text(
                        s.t('per_serving'),
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                    ButtonSegment(
                      value: true,
                      label: Text(
                        s.t('full_recipe'),
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  ],
                  selected: {showFull},
                  onSelectionChanged: (sel) => onToggleMode(sel.first),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${nutrition.calories}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.primary,
                        ),
                      ),
                      Text(
                        s.t('kcal'),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    children: [
                      _MacroBar(
                        label: s.t('protein'),
                        grams: nutrition.proteinG,
                        fraction: nutrition.proteinG / denom,
                        color: AppTheme.accent,
                      ),
                      const SizedBox(height: 8),
                      _MacroBar(
                        label: s.t('carbs'),
                        grams: nutrition.carbsG,
                        fraction: nutrition.carbsG / denom,
                        color: Colors.amber.shade700,
                      ),
                      const SizedBox(height: 8),
                      _MacroBar(
                        label: s.t('fat'),
                        grams: nutrition.fatG,
                        fraction: nutrition.fatG / denom,
                        color: AppTheme.primary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (nutrition.fiberG > 0 || nutrition.sugarG > 0) ...[
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Text(
                    '${s.t('fiber')}: ${_fmtG(nutrition.fiberG)}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${s.t('sugar')}: ${_fmtG(nutrition.sugarG)}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _fmtG(double value) {
    final v = value == value.roundToDouble()
        ? value.round().toString()
        : value.toStringAsFixed(1);
    return '${v}g';
  }
}

class _MacroBar extends StatelessWidget {
  final String label;
  final double grams;
  final double fraction;
  final Color color;

  const _MacroBar({
    required this.label,
    required this.grams,
    required this.fraction,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final valueText = grams == grams.roundToDouble()
        ? '${grams.round()}g'
        : '${grams.toStringAsFixed(1)}g';
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            Text(
              valueText,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: fraction.clamp(0.0, 1.0),
            minHeight: 6,
            color: color,
            backgroundColor: color.withValues(alpha: 0.14),
          ),
        ),
      ],
    );
  }
}

class _PillBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _PillBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppTheme.primary, size: 22),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Theme.of(context)
                .colorScheme
                .onSurface
                .withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }
}
