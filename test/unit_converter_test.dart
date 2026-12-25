import 'package:flutter_test/flutter_test.dart';
import 'package:yummy/core/utils/unit_converter.dart';

void main() {
  test('UnitConverter converts weights accurately', () {
    final oz = UnitConverter.convert(100, 'g', 'oz');
    expect(oz, isNotNull);
    expect(oz!, closeTo(3.53, 0.02));

    final g = UnitConverter.convert(1, 'lb', 'g');
    expect(g, closeTo(453.59, 0.1));
  });

  test('UnitConverter converts volumes accurately', () {
    final ml = UnitConverter.convert(1, 'cup', 'ml');
    expect(ml, closeTo(236.59, 0.1));

    final tsp = UnitConverter.convert(1, 'tbsp', 'tsp');
    expect(tsp, closeTo(3.0, 0.02));
  });

  test('UnitConverter returns null for incompatible dimensions', () {
    expect(UnitConverter.convert(100, 'g', 'cup'), isNull);
  });

  test('UnitConverter converts oven temperatures rounded to 5 degrees', () {
    expect(UnitConverter.celsiusToFahrenheit(180), 355);
    expect(UnitConverter.fahrenheitToCelsius(350), 175);
  });

  test('UnitConverter formats culinary fractions cleanly', () {
    expect(UnitConverter.formatAmount(0.5), '½');
    expect(UnitConverter.formatAmount(0.25), '¼');
    expect(UnitConverter.formatAmount(0.75), '¾');
    expect(UnitConverter.formatAmount(1.5), '1½');
    expect(UnitConverter.formatAmount(2.0), '2');
  });
}
