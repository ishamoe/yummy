import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../models/recipe.dart';
import '../providers/app_state.dart';

class _IngredientDraft {
  final TextEditingController nameEn;
  final TextEditingController nameFr;
  final TextEditingController nameAr;
  final TextEditingController metricAmount;
  final TextEditingController metricUnit;
  final TextEditingController usAmount;
  final TextEditingController usUnit;
  String category;

  _IngredientDraft({
    String nameEn = '',
    String nameFr = '',
    String nameAr = '',
    String metricAmount = '',
    String metricUnit = '',
    String usAmount = '',
    String usUnit = '',
    this.category = 'other',
  })  : nameEn = TextEditingController(text: nameEn),
        nameFr = TextEditingController(text: nameFr),
        nameAr = TextEditingController(text: nameAr),
        metricAmount = TextEditingController(text: metricAmount),
        metricUnit = TextEditingController(text: metricUnit),
        usAmount = TextEditingController(text: usAmount),
        usUnit = TextEditingController(text: usUnit);

  void dispose() {
    nameEn.dispose();
    nameFr.dispose();
    nameAr.dispose();
    metricAmount.dispose();
    metricUnit.dispose();
    usAmount.dispose();
    usUnit.dispose();
  }
}

class _StepDraft {
  final TextEditingController en;
  final TextEditingController fr;
  final TextEditingController ar;
  final TextEditingController timerMinutes;

  _StepDraft({
    String en = '',
    String fr = '',
    String ar = '',
    String timerMinutes = '',
  })  : en = TextEditingController(text: en),
        fr = TextEditingController(text: fr),
        ar = TextEditingController(text: ar),
        timerMinutes = TextEditingController(text: timerMinutes);

  void dispose() {
    en.dispose();
    fr.dispose();
    ar.dispose();
    timerMinutes.dispose();
  }
}

class AdminRecipeFormScreen extends StatefulWidget {
  final Recipe? existing;

  const AdminRecipeFormScreen({super.key, this.existing});

  @override
  State<AdminRecipeFormScreen> createState() => _AdminRecipeFormScreenState();
}

class _AdminRecipeFormScreenState extends State<AdminRecipeFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleEn;
  late final TextEditingController _titleFr;
  late final TextEditingController _titleAr;
  late final TextEditingController _descEn;
  late final TextEditingController _descFr;
  late final TextEditingController _descAr;
  late final TextEditingController _imageUrl;
  late final TextEditingController _videoUrl;
  late final TextEditingController _prepTime;
  late final TextEditingController _cookTime;
  late final TextEditingController _servings;
  late final TextEditingController _calories;
  late final TextEditingController _proteinG;
  late final TextEditingController _carbsG;
  late final TextEditingController _fatG;
  late final TextEditingController _fiberG;
  late final TextEditingController _sugarG;

  late String _category;
  late String _cuisine;
  late String _difficulty;
  late bool _isFeatured;
  late Set<String> _dietTags;
  final List<_IngredientDraft> _ingredients = [];
  final List<_StepDraft> _steps = [];

  bool _saving = false;
  bool _uploadingImage = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleEn = TextEditingController(text: e?.title.en ?? '');
    _titleFr = TextEditingController(text: e?.title.fr ?? '');
    _titleAr = TextEditingController(text: e?.title.ar ?? '');
    _descEn = TextEditingController(text: e?.description.en ?? '');
    _descFr = TextEditingController(text: e?.description.fr ?? '');
    _descAr = TextEditingController(text: e?.description.ar ?? '');
    _imageUrl = TextEditingController(text: e?.imageUrl ?? '');
    _videoUrl = TextEditingController(text: e?.videoUrl ?? '');
    _prepTime = TextEditingController(text: '${e?.prepTimeMinutes ?? 10}');
    _cookTime = TextEditingController(text: '${e?.cookTimeMinutes ?? 20}');
    _servings = TextEditingController(text: '${e?.servings ?? 4}');
    final nut = e?.nutrition;
    _calories = TextEditingController(
      text: (nut != null && nut.calories > 0) ? '${nut.calories}' : '',
    );
    _proteinG = TextEditingController(
      text: (nut != null && nut.proteinG > 0) ? '${nut.proteinG}' : '',
    );
    _carbsG = TextEditingController(
      text: (nut != null && nut.carbsG > 0) ? '${nut.carbsG}' : '',
    );
    _fatG = TextEditingController(
      text: (nut != null && nut.fatG > 0) ? '${nut.fatG}' : '',
    );
    _fiberG = TextEditingController(
      text: (nut != null && nut.fiberG > 0) ? '${nut.fiberG}' : '',
    );
    _sugarG = TextEditingController(
      text: (nut != null && nut.sugarG > 0) ? '${nut.sugarG}' : '',
    );

    _category = e?.category ?? 'dinner';
    _cuisine = e?.cuisine ?? 'international';
    _difficulty = e?.difficulty ?? 'easy';
    _isFeatured = e?.isFeatured ?? false;
    _dietTags = Set<String>.from(e?.dietTags ?? const []);

    if (e != null && e.ingredients.isNotEmpty) {
      for (final ing in e.ingredients) {
        _ingredients.add(
          _IngredientDraft(
            nameEn: ing.name.en,
            nameFr: ing.name.fr,
            nameAr: ing.name.ar,
            metricAmount: ing.metricAmount?.toString() ?? '',
            metricUnit: ing.metricUnit,
            usAmount: ing.usAmount?.toString() ?? '',
            usUnit: ing.usUnit,
            category: RecipeIngredient.allAisles.contains(ing.category)
                ? ing.category
                : 'other',
          ),
        );
      }
    } else {
      _ingredients.add(_IngredientDraft());
    }

    if (e != null && e.steps.isNotEmpty) {
      for (final step in e.steps) {
        _steps.add(
          _StepDraft(
            en: step.instruction.en,
            fr: step.instruction.fr,
            ar: step.instruction.ar,
            timerMinutes: step.timerMinutes?.toString() ?? '',
          ),
        );
      }
    } else {
      _steps.add(_StepDraft());
    }
  }

  @override
  void dispose() {
    _titleEn.dispose();
    _titleFr.dispose();
    _titleAr.dispose();
    _descEn.dispose();
    _descFr.dispose();
    _descAr.dispose();
    _imageUrl.dispose();
    _videoUrl.dispose();
    _prepTime.dispose();
    _cookTime.dispose();
    _servings.dispose();
    _calories.dispose();
    _proteinG.dispose();
    _carbsG.dispose();
    _fatG.dispose();
    _fiberG.dispose();
    _sugarG.dispose();
    for (final i in _ingredients) {
      i.dispose();
    }
    for (final s in _steps) {
      s.dispose();
    }
    super.dispose();
  }

  Future<void> _pickAndUploadImage() async {
    final state = context.read<AppState>();
    if (!state.isFirebaseOnline) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Connect Firebase Storage to upload photos directly. In Demo Mode, paste an image URL.',
          ),
        ),
      );
      return;
    }

    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1200,
    );
    if (picked == null) return;

    setState(() => _uploadingImage = true);
    try {
      final bytes = await picked.readAsBytes();
      final url = await state.uploadRecipeImage(bytes, picked.name);
      _imageUrl.text = url;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _uploadingImage = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final s = AppStrings.of(context);
    final state = context.read<AppState>();

    final parsedIngredients = _ingredients
        .where((d) => d.nameEn.text.trim().isNotEmpty)
        .map(
          (d) => RecipeIngredient(
            name: LocalizedText(
              en: d.nameEn.text.trim(),
              fr: d.nameFr.text.trim(),
              ar: d.nameAr.text.trim(),
            ),
            metricAmount: double.tryParse(d.metricAmount.text.trim()),
            metricUnit: d.metricUnit.text.trim(),
            usAmount: double.tryParse(d.usAmount.text.trim()),
            usUnit: d.usUnit.text.trim(),
            category: d.category,
          ),
        )
        .toList();

    final parsedSteps = _steps
        .where((d) => d.en.text.trim().isNotEmpty)
        .map(
          (d) => RecipeStep(
            instruction: LocalizedText(
              en: d.en.text.trim(),
              fr: d.fr.text.trim(),
              ar: d.ar.text.trim(),
            ),
            timerMinutes: int.tryParse(d.timerMinutes.text.trim()),
          ),
        )
        .toList();

    final nutritionDraft = NutritionInfo(
      calories: int.tryParse(_calories.text.trim()) ?? 0,
      proteinG: double.tryParse(_proteinG.text.trim()) ?? 0,
      carbsG: double.tryParse(_carbsG.text.trim()) ?? 0,
      fatG: double.tryParse(_fatG.text.trim()) ?? 0,
      fiberG: double.tryParse(_fiberG.text.trim()) ?? 0,
      sugarG: double.tryParse(_sugarG.text.trim()) ?? 0,
    );

    final existing = widget.existing;
    final recipe = Recipe(
      id: existing?.id ?? '',
      title: LocalizedText(
        en: _titleEn.text.trim(),
        fr: _titleFr.text.trim(),
        ar: _titleAr.text.trim(),
      ),
      description: LocalizedText(
        en: _descEn.text.trim(),
        fr: _descFr.text.trim(),
        ar: _descAr.text.trim(),
      ),
      imageUrl: _imageUrl.text.trim(),
      videoUrl: _videoUrl.text.trim(),
      category: _category,
      cuisine: _cuisine,
      difficulty: _difficulty,
      dietTags: _dietTags.toList(),
      tags: existing?.tags ?? const [],
      prepTimeMinutes: int.tryParse(_prepTime.text.trim()) ?? 10,
      cookTimeMinutes: int.tryParse(_cookTime.text.trim()) ?? 15,
      servings: int.tryParse(_servings.text.trim()) ?? 4,
      isFeatured: _isFeatured,
      nutrition: nutritionDraft.hasData ? nutritionDraft : null,
      ratingAvg: existing?.ratingAvg ?? 0,
      ratingCount: existing?.ratingCount ?? 0,
      viewCount: existing?.viewCount ?? 0,
      cookCount: existing?.cookCount ?? 0,
      favoriteCount: existing?.favoriteCount ?? 0,
      ingredients: parsedIngredients,
      steps: parsedSteps,
      createdAt: existing?.createdAt ?? DateTime.now(),
    );

    setState(() => _saving = true);
    try {
      await state.saveRecipe(recipe, isNew: widget.existing == null);
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.accent,
            content: Text(s.t('recipe_saved')),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Save failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final isEdit = widget.existing != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? s.t('edit_recipe') : s.t('new_recipe')),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            // Localized Titles
            TextFormField(
              controller: _titleEn,
              decoration: InputDecoration(labelText: s.t('title_en')),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _titleFr,
              decoration: InputDecoration(labelText: s.t('title_fr')),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _titleAr,
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(labelText: s.t('title_ar')),
            ),
            const SizedBox(height: 16),
            // Localized Descriptions
            TextFormField(
              controller: _descEn,
              maxLines: 2,
              decoration: InputDecoration(labelText: s.t('desc_en')),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _descFr,
              maxLines: 2,
              decoration: InputDecoration(labelText: s.t('desc_fr')),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _descAr,
              maxLines: 2,
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(labelText: s.t('desc_ar')),
            ),
            const SizedBox(height: 16),
            // Image & Video
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _imageUrl,
                    decoration: InputDecoration(labelText: s.t('image_url')),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: _uploadingImage ? null : _pickAndUploadImage,
                  icon: _uploadingImage
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.photo_library_outlined, size: 18),
                  label: Text(s.t('pick_image')),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _videoUrl,
              decoration: InputDecoration(labelText: s.t('video_url')),
            ),
            const SizedBox(height: 16),
            // Category & Difficulty
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _category,
                    decoration: InputDecoration(labelText: s.t('category')),
                    items: Recipe.allCategories
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(s.t('cat_$c')),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _category = v);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _difficulty,
                    decoration: InputDecoration(labelText: s.t('difficulty')),
                    items: Recipe.allDifficulties
                        .map(
                          (d) => DropdownMenuItem(
                            value: d,
                            child: Text(s.t('diff_$d')),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _difficulty = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _cuisine,
              decoration: InputDecoration(labelText: s.t('cuisine')),
              items: Recipe.allCuisines
                  .map(
                    (c) => DropdownMenuItem(
                      value: c,
                      child: Text(s.t('cuisine_$c')),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _cuisine = v);
              },
            ),
            const SizedBox(height: 12),
            // Prep / Cook / Servings
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _prepTime,
                    keyboardType: TextInputType.number,
                    decoration:
                        InputDecoration(labelText: s.t('prep_time_min')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _cookTime,
                    keyboardType: TextInputType.number,
                    decoration:
                        InputDecoration(labelText: s.t('cook_time_min')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _servings,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: s.t('servings')),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(s.t('featured')),
              value: _isFeatured,
              onChanged: (v) => setState(() => _isFeatured = v),
            ),
            const SizedBox(height: 8),
            Card(
              child: ExpansionTile(
                title: Text(
                  s.t('nutrition_optional'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _calories,
                          keyboardType: TextInputType.number,
                          decoration:
                              InputDecoration(labelText: '${s.t('calories')} (${s.t('kcal')})'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: _proteinG,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(labelText: '${s.t('protein')} (g)'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _carbsG,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(labelText: '${s.t('carbs')} (g)'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: _fatG,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(labelText: '${s.t('fat')} (g)'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _fiberG,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(labelText: '${s.t('fiber')} (g)'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: _sugarG,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(labelText: '${s.t('sugar')} (g)'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              s.t('dietary'),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final tag in Recipe.allDietTags)
                  FilterChip(
                    showCheckmark: false,
                    label: Text(s.t('diet_$tag')),
                    selected: _dietTags.contains(tag),
                    selectedColor: AppTheme.primary,
                    labelStyle: TextStyle(
                      color: _dietTags.contains(tag) ? Colors.white : null,
                    ),
                    onSelected: (sel) {
                      setState(() {
                        if (sel) {
                          _dietTags.add(tag);
                        } else {
                          _dietTags.remove(tag);
                        }
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 22),
            // Ingredients Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  s.t('ingredients'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
                TextButton.icon(
                  onPressed: () =>
                      setState(() => _ingredients.add(_IngredientDraft())),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(s.t('add_ingredient')),
                ),
              ],
            ),
            for (var i = 0; i < _ingredients.length; i++)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _ingredients[i].nameEn,
                              decoration: const InputDecoration(
                                labelText: 'Ingredient (EN) *',
                              ),
                            ),
                          ),
                          if (_ingredients.length > 1)
                            IconButton(
                              icon: const Icon(Icons.close_rounded,
                                  color: Colors.red),
                              onPressed: () {
                                setState(() {
                                  _ingredients[i].dispose();
                                  _ingredients.removeAt(i);
                                });
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _ingredients[i].nameFr,
                              decoration: const InputDecoration(labelText: 'FR'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: _ingredients[i].nameAr,
                              textDirection: TextDirection.rtl,
                              decoration: const InputDecoration(labelText: 'AR'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _ingredients[i].metricAmount,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              decoration: const InputDecoration(
                                  labelText: 'Metric qty'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: _ingredients[i].metricUnit,
                              decoration:
                                  const InputDecoration(labelText: 'Unit (g/ml)'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: _ingredients[i].usAmount,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              decoration:
                                  const InputDecoration(labelText: 'US qty'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: _ingredients[i].usUnit,
                              decoration:
                                  const InputDecoration(labelText: 'Unit (cup)'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _ingredients[i].category,
                        decoration: InputDecoration(labelText: s.t('aisle')),
                        items: RecipeIngredient.allAisles
                            .map(
                              (a) => DropdownMenuItem(
                                value: a,
                                child: Text(s.t('aisle_$a')),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            setState(() => _ingredients[i].category = v);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 20),
            // Steps Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  s.t('steps'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => setState(() => _steps.add(_StepDraft())),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(s.t('add_step')),
                ),
              ],
            ),
            for (var i = 0; i < _steps.length; i++)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text(
                            '${s.t('step_of')} ${i + 1}',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          const Spacer(),
                          if (_steps.length > 1)
                            IconButton(
                              icon: const Icon(Icons.close_rounded,
                                  color: Colors.red),
                              onPressed: () {
                                setState(() {
                                  _steps[i].dispose();
                                  _steps.removeAt(i);
                                });
                              },
                            ),
                        ],
                      ),
                      TextFormField(
                        controller: _steps[i].en,
                        maxLines: 2,
                        decoration:
                            const InputDecoration(labelText: 'Step (EN) *'),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _steps[i].fr,
                        maxLines: 2,
                        decoration: const InputDecoration(labelText: 'Step (FR)'),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _steps[i].ar,
                        maxLines: 2,
                        textDirection: TextDirection.rtl,
                        decoration: const InputDecoration(labelText: 'Step (AR)'),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _steps[i].timerMinutes,
                        keyboardType: TextInputType.number,
                        decoration:
                            InputDecoration(labelText: s.t('timer_optional')),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 54),
              ),
              child: _saving
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Text(s.t('save')),
            ),
          ],
        ),
      ),
    );
  }
}
