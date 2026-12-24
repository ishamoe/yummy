import 'package:flutter_test/flutter_test.dart';
import 'package:yummy/models/recipe.dart';

void main() {
  test('LocalizedText falls back to English when translation is empty', () {
    const text = LocalizedText(en: 'Pasta', fr: 'Pâtes', ar: '');
    expect(text.forLocale('en'), 'Pasta');
    expect(text.forLocale('fr'), 'Pâtes');
    expect(text.forLocale('ar'), 'Pasta');
  });

  test('RecipeIngredient scales and formats Metric and US units', () {
    const ing = RecipeIngredient(
      name: LocalizedText(en: 'flour', fr: 'farine'),
      metricAmount: 200,
      metricUnit: 'g',
      usAmount: 1.5,
      usUnit: 'cup',
    );

    expect(
      ing.format(languageCode: 'en', useMetric: true, scaleFactor: 1.5),
      '300 g flour',
    );
    expect(
      ing.format(languageCode: 'en', useMetric: false, scaleFactor: 2.0),
      '3 cup flour',
    );
  });
}
