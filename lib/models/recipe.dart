import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/utils/unit_converter.dart';

/// Stores translations for any recipe text field.
/// Falls back cleanly to English ('en') if a translation is missing.
class LocalizedText {
  final String en;
  final String fr;
  final String ar;

  const LocalizedText({
    required this.en,
    this.fr = '',
    this.ar = '',
  });

  String forLocale(String languageCode) {
    switch (languageCode) {
      case 'fr':
        return fr.trim().isNotEmpty ? fr : en;
      case 'ar':
        return ar.trim().isNotEmpty ? ar : en;
      case 'en':
      default:
        return en;
    }
  }

  /// Checks all languages so searching works regardless of the active locale.
  bool matchesQuery(String query) {
    final q = query.toLowerCase();
    return en.toLowerCase().contains(q) ||
        fr.toLowerCase().contains(q) ||
        ar.toLowerCase().contains(q);
  }

  Map<String, dynamic> toMap() => {
        'en': en,
        'fr': fr,
        'ar': ar,
      };

  factory LocalizedText.fromDynamic(dynamic raw) {
    if (raw is Map) {
      return LocalizedText(
        en: (raw['en'] ?? '').toString(),
        fr: (raw['fr'] ?? '').toString(),
        ar: (raw['ar'] ?? '').toString(),
      );
    }
    if (raw is String) {
      return LocalizedText(en: raw);
    }
    return const LocalizedText(en: '');
  }
}

/// Optional nutrition breakdown per serving.
class NutritionInfo {
  final int calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fiberG;
  final double sugarG;

  const NutritionInfo({
    this.calories = 0,
    this.proteinG = 0,
    this.carbsG = 0,
    this.fatG = 0,
    this.fiberG = 0,
    this.sugarG = 0,
  });

  bool get isEmpty =>
      calories == 0 &&
      proteinG == 0 &&
      carbsG == 0 &&
      fatG == 0 &&
      fiberG == 0 &&
      sugarG == 0;

  bool get hasData => !isEmpty;

  /// Scales nutrition values by [factor] (e.g. number of servings).
  NutritionInfo scaled(double factor) {
    return NutritionInfo(
      calories: (calories * factor).round(),
      proteinG: double.parse((proteinG * factor).toStringAsFixed(1)),
      carbsG: double.parse((carbsG * factor).toStringAsFixed(1)),
      fatG: double.parse((fatG * factor).toStringAsFixed(1)),
      fiberG: double.parse((fiberG * factor).toStringAsFixed(1)),
      sugarG: double.parse((sugarG * factor).toStringAsFixed(1)),
    );
  }

  Map<String, dynamic> toMap() => {
        'calories': calories,
        'proteinG': proteinG,
        'carbsG': carbsG,
        'fatG': fatG,
        'fiberG': fiberG,
        'sugarG': sugarG,
      };

  static NutritionInfo? fromDynamic(dynamic raw) {
    if (raw is! Map) return null;
    final info = NutritionInfo(
      calories: (raw['calories'] as num?)?.toInt() ?? 0,
      proteinG: (raw['proteinG'] as num?)?.toDouble() ?? 0,
      carbsG: (raw['carbsG'] as num?)?.toDouble() ?? 0,
      fatG: (raw['fatG'] as num?)?.toDouble() ?? 0,
      fiberG: (raw['fiberG'] as num?)?.toDouble() ?? 0,
      sugarG: (raw['sugarG'] as num?)?.toDouble() ?? 0,
    );
    return info.isEmpty ? null : info;
  }
}

class RecipeIngredient {
  final LocalizedText name;
  final double? metricAmount;
  final String metricUnit;
  final double? usAmount;
  final String usUnit;
  final String category; // produce, meat, dairy, pantry, spices, bakery, beverages, other

  const RecipeIngredient({
    required this.name,
    this.metricAmount,
    this.metricUnit = '',
    this.usAmount,
    this.usUnit = '',
    this.category = 'other',
  });

  static const List<String> allAisles = [
    'produce',
    'meat',
    'dairy',
    'pantry',
    'spices',
    'bakery',
    'beverages',
    'other',
  ];

  /// Resolves the scaled quantity & unit using Metric/US preference or an explicit [unitOverride].
  ConvertedQuantity? resolveQuantity({
    required bool useMetric,
    required double scaleFactor,
    String? unitOverride,
  }) {
    if (unitOverride != null && unitOverride.isNotEmpty) {
      final baseAmount = useMetric
          ? (metricAmount ?? usAmount)
          : (usAmount ?? metricAmount);
      final baseUnit = useMetric
          ? (metricUnit.isNotEmpty ? metricUnit : usUnit)
          : (usUnit.isNotEmpty ? usUnit : metricUnit);
      if (baseAmount != null && baseUnit.isNotEmpty) {
        final converted = UnitConverter.convert(
          baseAmount * scaleFactor,
          baseUnit,
          unitOverride,
        );
        if (converted != null) {
          return ConvertedQuantity(converted, unitOverride);
        }
      }
    }

    if (useMetric) {
      if (metricAmount == null || metricAmount == 0) return null;
      return ConvertedQuantity(metricAmount! * scaleFactor, metricUnit);
    }

    // US / Imperial mode
    if (usAmount != null && usAmount != 0) {
      return ConvertedQuantity(
        usAmount! * scaleFactor,
        usUnit.isNotEmpty ? usUnit : metricUnit,
      );
    }
    if (metricAmount == null || metricAmount == 0) return null;
    if (metricUnit.trim().isNotEmpty) {
      return UnitConverter.autoToUs(metricAmount! * scaleFactor, metricUnit);
    }
    return ConvertedQuantity(metricAmount! * scaleFactor, '');
  }

  /// Returns a formatted ingredient line scaled by [scaleFactor].
  String format({
    required String languageCode,
    required bool useMetric,
    required double scaleFactor,
    String? unitOverride,
  }) {
    final label = name.forLocale(languageCode);
    final qty = resolveQuantity(
      useMetric: useMetric,
      scaleFactor: scaleFactor,
      unitOverride: unitOverride,
    );
    if (qty == null || qty.amount == 0) return label;

    final useFractions = !useMetric ||
        UnitConverter.normalizeUnit(qty.unit) == 'cup' ||
        UnitConverter.normalizeUnit(qty.unit) == 'tbsp' ||
        UnitConverter.normalizeUnit(qty.unit) == 'tsp';
    final formattedNum = UnitConverter.formatAmount(
      qty.amount,
      useFractions: useFractions,
    );
    if (qty.unit.isEmpty) return '$formattedNum $label';
    return '$formattedNum ${qty.unit} $label';
  }

  Map<String, dynamic> toMap() => {
        'name': name.toMap(),
        'metricAmount': metricAmount,
        'metricUnit': metricUnit,
        'usAmount': usAmount,
        'usUnit': usUnit,
        'category': category,
      };

  factory RecipeIngredient.fromMap(Map<String, dynamic> map) {
    return RecipeIngredient(
      name: LocalizedText.fromDynamic(map['name']),
      metricAmount: (map['metricAmount'] as num?)?.toDouble(),
      metricUnit: (map['metricUnit'] ?? '').toString(),
      usAmount: (map['usAmount'] as num?)?.toDouble(),
      usUnit: (map['usUnit'] ?? '').toString(),
      category: (map['category'] ?? 'other').toString(),
    );
  }
}

class RecipeStep {
  final LocalizedText? title;
  final LocalizedText instruction;
  final int? timerMinutes;
  final String timerLabel;

  const RecipeStep({
    this.title,
    required this.instruction,
    this.timerMinutes,
    this.timerLabel = '',
  });

  Map<String, dynamic> toMap() => {
        if (title != null) 'title': title!.toMap(),
        'instruction': instruction.toMap(),
        'timerMinutes': timerMinutes,
        if (timerLabel.isNotEmpty) 'timerLabel': timerLabel,
      };

  factory RecipeStep.fromMap(Map<String, dynamic> map) {
    return RecipeStep(
      title: map['title'] != null
          ? LocalizedText.fromDynamic(map['title'])
          : null,
      instruction: LocalizedText.fromDynamic(map['instruction']),
      timerMinutes: (map['timerMinutes'] as num?)?.toInt(),
      timerLabel: (map['timerLabel'] ?? '').toString(),
    );
  }
}

class Recipe {
  final String id;
  final LocalizedText title;
  final LocalizedText description;
  final String imageUrl;
  final String videoUrl;
  final String category; // breakfast, lunch, dinner, dessert, snack, drink, moroccan
  final String cuisine; // moroccan, italian, mediterranean, american, asian, french, mexican, international
  final String difficulty; // easy, medium, hard
  final List<String> dietTags; // vegetarian, vegan, gluten_free, dairy_free, low_carb, halal
  final List<String> tags;
  final int prepTimeMinutes;
  final int cookTimeMinutes;
  final int servings;
  final bool isFeatured;
  final NutritionInfo? nutrition; // per serving
  final double ratingAvg;
  final int ratingCount;
  final int viewCount;
  final int cookCount;
  final int favoriteCount;
  final List<RecipeIngredient> ingredients;
  final List<RecipeStep> steps;
  final DateTime createdAt;

  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    this.videoUrl = '',
    required this.category,
    this.cuisine = 'international',
    this.difficulty = 'easy',
    this.dietTags = const [],
    this.tags = const [],
    required this.prepTimeMinutes,
    required this.cookTimeMinutes,
    this.servings = 4,
    this.isFeatured = false,
    this.nutrition,
    this.ratingAvg = 0,
    this.ratingCount = 0,
    this.viewCount = 0,
    this.cookCount = 0,
    this.favoriteCount = 0,
    required this.ingredients,
    required this.steps,
    required this.createdAt,
  });

  int get totalTimeMinutes => prepTimeMinutes + cookTimeMinutes;

  bool get isVegetarian =>
      dietTags.contains('vegetarian') || dietTags.contains('vegan');

  /// Weighted engagement score used for Trending discovery sections.
  double get trendingScore =>
      (favoriteCount * 3.0) +
      (cookCount * 4.0) +
      (viewCount * 0.5) +
      (ratingAvg * ratingCount * 2.0) +
      (isFeatured ? 10.0 : 0.0);

  static const List<String> allCategories = [
    'breakfast',
    'lunch',
    'dinner',
    'dessert',
    'snack',
    'drink',
    'moroccan',
  ];

  static const List<String> allCuisines = [
    'moroccan',
    'mediterranean',
    'italian',
    'french',
    'middle_eastern',
    'asian',
    'american',
    'mexican',
    'international',
  ];

  static const List<String> allDifficulties = [
    'easy',
    'medium',
    'hard',
  ];

  static const List<String> allDietTags = [
    'vegetarian',
    'vegan',
    'gluten_free',
    'dairy_free',
    'low_carb',
    'halal',
  ];

  Recipe copyWith({
    String? id,
    LocalizedText? title,
    LocalizedText? description,
    String? imageUrl,
    String? videoUrl,
    String? category,
    String? cuisine,
    String? difficulty,
    List<String>? dietTags,
    List<String>? tags,
    int? prepTimeMinutes,
    int? cookTimeMinutes,
    int? servings,
    bool? isFeatured,
    NutritionInfo? nutrition,
    double? ratingAvg,
    int? ratingCount,
    int? viewCount,
    int? cookCount,
    int? favoriteCount,
    List<RecipeIngredient>? ingredients,
    List<RecipeStep>? steps,
    DateTime? createdAt,
  }) {
    return Recipe(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      videoUrl: videoUrl ?? this.videoUrl,
      category: category ?? this.category,
      cuisine: cuisine ?? this.cuisine,
      difficulty: difficulty ?? this.difficulty,
      dietTags: dietTags ?? this.dietTags,
      tags: tags ?? this.tags,
      prepTimeMinutes: prepTimeMinutes ?? this.prepTimeMinutes,
      cookTimeMinutes: cookTimeMinutes ?? this.cookTimeMinutes,
      servings: servings ?? this.servings,
      isFeatured: isFeatured ?? this.isFeatured,
      nutrition: nutrition ?? this.nutrition,
      ratingAvg: ratingAvg ?? this.ratingAvg,
      ratingCount: ratingCount ?? this.ratingCount,
      viewCount: viewCount ?? this.viewCount,
      cookCount: cookCount ?? this.cookCount,
      favoriteCount: favoriteCount ?? this.favoriteCount,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'title': title.toMap(),
        'description': description.toMap(),
        'imageUrl': imageUrl,
        'videoUrl': videoUrl,
        'category': category,
        'cuisine': cuisine,
        'difficulty': difficulty,
        'dietTags': dietTags,
        'tags': tags,
        'prepTimeMinutes': prepTimeMinutes,
        'cookTimeMinutes': cookTimeMinutes,
        'servings': servings,
        'isFeatured': isFeatured,
        if (nutrition != null && nutrition!.hasData)
          'nutrition': nutrition!.toMap(),
        'ratingAvg': ratingAvg,
        'ratingCount': ratingCount,
        'viewCount': viewCount,
        'cookCount': cookCount,
        'favoriteCount': favoriteCount,
        'ingredients': ingredients.map((e) => e.toMap()).toList(),
        'steps': steps.map((e) => e.toMap()).toList(),
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': FieldValue.serverTimestamp(),
      };

  factory Recipe.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    final createdRaw = data['createdAt'];
    DateTime createdAt;
    if (createdRaw is Timestamp) {
      createdAt = createdRaw.toDate();
    } else {
      createdAt = DateTime.now();
    }

    return Recipe(
      id: doc.id,
      title: LocalizedText.fromDynamic(data['title']),
      description: LocalizedText.fromDynamic(data['description']),
      imageUrl: (data['imageUrl'] ?? '').toString(),
      videoUrl: (data['videoUrl'] ?? '').toString(),
      category: (data['category'] ?? 'dinner').toString(),
      cuisine: (data['cuisine'] ?? 'international').toString(),
      difficulty: (data['difficulty'] ?? 'easy').toString(),
      dietTags: List<String>.from(data['dietTags'] ?? const []),
      tags: List<String>.from(data['tags'] ?? const []),
      prepTimeMinutes: (data['prepTimeMinutes'] as num?)?.toInt() ?? 10,
      cookTimeMinutes: (data['cookTimeMinutes'] as num?)?.toInt() ?? 15,
      servings: (data['servings'] as num?)?.toInt() ?? 4,
      isFeatured: data['isFeatured'] == true,
      nutrition: NutritionInfo.fromDynamic(data['nutrition']),
      ratingAvg: (data['ratingAvg'] as num?)?.toDouble() ?? 0,
      ratingCount: (data['ratingCount'] as num?)?.toInt() ?? 0,
      viewCount: (data['viewCount'] as num?)?.toInt() ?? 0,
      cookCount: (data['cookCount'] as num?)?.toInt() ?? 0,
      favoriteCount: (data['favoriteCount'] as num?)?.toInt() ?? 0,
      ingredients: (data['ingredients'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((e) => RecipeIngredient.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      steps: (data['steps'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((e) => RecipeStep.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      createdAt: createdAt,
    );
  }
}

class ShoppingItem {
  final String id;
  final String text;
  final bool isChecked;

  const ShoppingItem({
    required this.id,
    required this.text,
    this.isChecked = false,
  });

  ShoppingItem copyWith({bool? isChecked}) {
    return ShoppingItem(
      id: id,
      text: text,
      isChecked: isChecked ?? this.isChecked,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'isChecked': isChecked,
      };

  factory ShoppingItem.fromJson(Map<String, dynamic> map) {
    return ShoppingItem(
      id: (map['id'] ?? '').toString(),
      text: (map['text'] ?? '').toString(),
      isChecked: map['isChecked'] == true,
    );
  }
}
