import 'package:cloud_firestore/cloud_firestore.dart';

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

class RecipeIngredient {
  final LocalizedText name;
  final double? metricAmount;
  final String metricUnit;
  final double? usAmount;
  final String usUnit;

  const RecipeIngredient({
    required this.name,
    this.metricAmount,
    this.metricUnit = '',
    this.usAmount,
    this.usUnit = '',
  });

  /// Returns a formatted ingredient line scaled by [scaleFactor].
  String format({
    required String languageCode,
    required bool useMetric,
    required double scaleFactor,
  }) {
    final amount = useMetric ? metricAmount : (usAmount ?? metricAmount);
    final unit = useMetric
        ? metricUnit
        : (usUnit.isNotEmpty ? usUnit : metricUnit);

    final label = name.forLocale(languageCode);
    if (amount == null || amount == 0) return label;

    final scaled = amount * scaleFactor;
    final formattedNum = _formatNumber(scaled);
    if (unit.isEmpty) return '$formattedNum $label';
    return '$formattedNum $unit $label';
  }

  static String _formatNumber(double value) {
    if ((value - value.roundToDouble()).abs() < 0.01) {
      return value.round().toString();
    }
    final oneDec = double.parse(value.toStringAsFixed(1));
    if ((oneDec - oneDec.roundToDouble()).abs() < 0.01) {
      return oneDec.round().toString();
    }
    return oneDec.toString();
  }

  Map<String, dynamic> toMap() => {
        'name': name.toMap(),
        'metricAmount': metricAmount,
        'metricUnit': metricUnit,
        'usAmount': usAmount,
        'usUnit': usUnit,
      };

  factory RecipeIngredient.fromMap(Map<String, dynamic> map) {
    return RecipeIngredient(
      name: LocalizedText.fromDynamic(map['name']),
      metricAmount: (map['metricAmount'] as num?)?.toDouble(),
      metricUnit: (map['metricUnit'] ?? '').toString(),
      usAmount: (map['usAmount'] as num?)?.toDouble(),
      usUnit: (map['usUnit'] ?? '').toString(),
    );
  }
}

class RecipeStep {
  final LocalizedText instruction;
  final int? timerMinutes;

  const RecipeStep({
    required this.instruction,
    this.timerMinutes,
  });

  Map<String, dynamic> toMap() => {
        'instruction': instruction.toMap(),
        'timerMinutes': timerMinutes,
      };

  factory RecipeStep.fromMap(Map<String, dynamic> map) {
    return RecipeStep(
      instruction: LocalizedText.fromDynamic(map['instruction']),
      timerMinutes: (map['timerMinutes'] as num?)?.toInt(),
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
  final String difficulty; // easy, medium, hard
  final List<String> dietTags; // vegetarian, vegan, gluten_free, dairy_free, low_carb, halal
  final int prepTimeMinutes;
  final int cookTimeMinutes;
  final int servings;
  final bool isFeatured;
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
    this.difficulty = 'easy',
    this.dietTags = const [],
    required this.prepTimeMinutes,
    required this.cookTimeMinutes,
    this.servings = 4,
    this.isFeatured = false,
    required this.ingredients,
    required this.steps,
    required this.createdAt,
  });

  int get totalTimeMinutes => prepTimeMinutes + cookTimeMinutes;

  bool get isVegetarian =>
      dietTags.contains('vegetarian') || dietTags.contains('vegan');

  static const List<String> allCategories = [
    'breakfast',
    'lunch',
    'dinner',
    'dessert',
    'snack',
    'drink',
    'moroccan',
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
    String? difficulty,
    List<String>? dietTags,
    int? prepTimeMinutes,
    int? cookTimeMinutes,
    int? servings,
    bool? isFeatured,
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
      difficulty: difficulty ?? this.difficulty,
      dietTags: dietTags ?? this.dietTags,
      prepTimeMinutes: prepTimeMinutes ?? this.prepTimeMinutes,
      cookTimeMinutes: cookTimeMinutes ?? this.cookTimeMinutes,
      servings: servings ?? this.servings,
      isFeatured: isFeatured ?? this.isFeatured,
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
        'difficulty': difficulty,
        'dietTags': dietTags,
        'prepTimeMinutes': prepTimeMinutes,
        'cookTimeMinutes': cookTimeMinutes,
        'servings': servings,
        'isFeatured': isFeatured,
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
      difficulty: (data['difficulty'] ?? 'easy').toString(),
      dietTags: List<String>.from(data['dietTags'] ?? const []),
      prepTimeMinutes: (data['prepTimeMinutes'] as num?)?.toInt() ?? 10,
      cookTimeMinutes: (data['cookTimeMinutes'] as num?)?.toInt() ?? 15,
      servings: (data['servings'] as num?)?.toInt() ?? 4,
      isFeatured: data['isFeatured'] == true,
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
