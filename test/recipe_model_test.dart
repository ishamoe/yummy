import 'package:flutter_test/flutter_test.dart';
import 'package:yummy/models/recipe.dart';

void main() {
  test('LocalizedText falls back to English when translation is empty', () {
    const text = LocalizedText(en: 'Pasta', fr: 'Pâtes', ar: '');
    expect(text.forLocale('en'), 'Pasta');
    expect(text.forLocale('fr'), 'Pâtes');
    expect(text.forLocale('ar'), 'Pasta');
  });

  test('RecipeIngredient scales and formats Metric and US units with fractions', () {
    const ing = RecipeIngredient(
      name: LocalizedText(en: 'flour', fr: 'farine'),
      metricAmount: 200,
      metricUnit: 'g',
      usAmount: 1.5,
      usUnit: 'cup',
      category: 'pantry',
    );

    expect(
      ing.format(languageCode: 'en', useMetric: true, scaleFactor: 1.5),
      '300 g flour',
    );
    expect(
      ing.format(languageCode: 'en', useMetric: false, scaleFactor: 1.0),
      '1½ cup flour',
    );
    expect(
      ing.format(languageCode: 'en', useMetric: false, scaleFactor: 2.0),
      '3 cup flour',
    );
  });

  test('RecipeIngredient auto-converts metric to US when usAmount is missing', () {
    const ing = RecipeIngredient(
      name: LocalizedText(en: 'olive oil'),
      metricAmount: 30,
      metricUnit: 'ml',
    );

    final formatted = ing.format(
      languageCode: 'en',
      useMetric: false,
      scaleFactor: 1.0,
    );
    expect(formatted, '2 tbsp olive oil');
  });

  test('NutritionInfo scales accurately and omits empty maps', () {
    const info = NutritionInfo(
      calories: 400,
      proteinG: 25,
      carbsG: 40,
      fatG: 15,
      fiberG: 5,
      sugarG: 8,
    );

    final doubled = info.scaled(2.0);
    expect(doubled.calories, 800);
    expect(doubled.proteinG, 50);
    expect(doubled.carbsG, 80);
    expect(doubled.fatG, 30);

    expect(NutritionInfo.fromDynamic({'calories': 0}), isNull);
    expect(NutritionInfo.fromDynamic(info.toMap())?.calories, 400);
  });
}
