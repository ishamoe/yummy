/// Smart culinary unit conversion & fraction formatting utility.
/// Supports Metric <-> US/Imperial conversions and clean kitchen fractions.
class ConvertedQuantity {
  final double amount;
  final String unit;

  const ConvertedQuantity(this.amount, this.unit);
}

class UnitConverter {
  static const Map<String, double> _weightToGrams = {
    'g': 1.0,
    'kg': 1000.0,
    'mg': 0.001,
    'oz': 28.3495,
    'lb': 453.592,
  };

  static const Map<String, double> _volumeToMl = {
    'ml': 1.0,
    'l': 1000.0,
    'tsp': 4.92892,
    'tbsp': 14.7868,
    'fl oz': 29.5735,
    'cup': 236.588,
    'cups': 236.588,
  };

  static String normalizeUnit(String raw) {
    final u = raw.trim().toLowerCase();
    switch (u) {
      case 'gram':
      case 'grams':
      case 'gr':
        return 'g';
      case 'kilogram':
      case 'kilograms':
        return 'kg';
      case 'ounce':
      case 'ounces':
        return 'oz';
      case 'pound':
      case 'pounds':
      case 'lbs':
        return 'lb';
      case 'liter':
      case 'liters':
      case 'litre':
      case 'litres':
        return 'l';
      case 'milliliter':
      case 'milliliters':
      case 'millilitre':
        return 'ml';
      case 'teaspoon':
      case 'teaspoons':
        return 'tsp';
      case 'tablespoon':
      case 'tablespoons':
        return 'tbsp';
      case 'cups':
        return 'cup';
      case 'floz':
      case 'fl. oz':
      case 'fl.oz':
        return 'fl oz';
      default:
        return u;
    }
  }

  /// Returns alternative compatible units that a user can switch between.
  static List<String> compatibleUnits(String rawUnit) {
    final u = normalizeUnit(rawUnit);
    if (_weightToGrams.containsKey(u)) {
      return const ['g', 'kg', 'oz', 'lb'];
    }
    if (_volumeToMl.containsKey(u)) {
      return const ['ml', 'l', 'tsp', 'tbsp', 'cup', 'fl oz'];
    }
    return const [];
  }

  /// Converts [amount] from [fromUnit] to [toUnit].
  /// Returns `null` if the two units belong to different dimensions.
  static double? convert(double amount, String fromUnit, String toUnit) {
    final from = normalizeUnit(fromUnit);
    final to = normalizeUnit(toUnit);
    if (from == to) return amount;

    if (_weightToGrams.containsKey(from) && _weightToGrams.containsKey(to)) {
      final grams = amount * _weightToGrams[from]!;
      return grams / _weightToGrams[to]!;
    }
    if (_volumeToMl.containsKey(from) && _volumeToMl.containsKey(to)) {
      final ml = amount * _volumeToMl[from]!;
      return ml / _volumeToMl[to]!;
    }
    return null;
  }

  /// Automatically converts a metric quantity to a friendly US equivalent
  /// when explicit US fields are missing on an ingredient.
  static ConvertedQuantity autoToUs(double amount, String rawUnit) {
    final u = normalizeUnit(rawUnit);
    if (u == 'g' || u == 'kg') {
      final grams = amount * _weightToGrams[u]!;
      if (grams >= 453.592) {
        return ConvertedQuantity(grams / 453.592, 'lb');
      }
      return ConvertedQuantity(grams / 28.3495, 'oz');
    }
    if (u == 'ml' || u == 'l') {
      final ml = amount * _volumeToMl[u]!;
      if (ml >= 60) {
        return ConvertedQuantity(ml / 236.588, 'cup');
      }
      if (ml >= 14.5) {
        return ConvertedQuantity(ml / 14.7868, 'tbsp');
      }
      return ConvertedQuantity(ml / 4.92892, 'tsp');
    }
    return ConvertedQuantity(amount, rawUnit.trim());
  }

  /// Converts Celsius to Fahrenheit (rounded to nearest 5°F for ovens).
  static int celsiusToFahrenheit(num celsius) {
    final raw = (celsius * 9 / 5) + 32;
    return (raw / 5).round() * 5;
  }

  /// Converts Fahrenheit to Celsius (rounded to nearest 5°C for ovens).
  static int fahrenheitToCelsius(num fahrenheit) {
    final raw = (fahrenheit - 32) * 5 / 9;
    return (raw / 5).round() * 5;
  }

  /// Formats a numeric amount cleanly for cooking (supports culinary fractions
  /// like `¼`, `⅓`, `½`, `⅔`, `¾` when [useFractions] is true).
  static String formatAmount(double value, {bool useFractions = true}) {
    if (value <= 0) return '0';
    if ((value - value.roundToDouble()).abs() < 0.03) {
      return value.round().toString();
    }

    if (useFractions) {
      final whole = value.floor();
      final frac = value - whole;

      const candidates = <MapEntry<double, String>>[
        MapEntry(0.125, '⅛'),
        MapEntry(0.25, '¼'),
        MapEntry(0.333, '⅓'),
        MapEntry(0.5, '½'),
        MapEntry(0.667, '⅔'),
        MapEntry(0.75, '¾'),
      ];

      for (final entry in candidates) {
        if ((frac - entry.key).abs() < 0.045) {
          return whole == 0 ? entry.value : '$whole${entry.value}';
        }
      }
    }

    if (value >= 10) {
      return value.round().toString();
    }
    final oneDec = double.parse(value.toStringAsFixed(1));
    if ((oneDec - oneDec.roundToDouble()).abs() < 0.01) {
      return oneDec.round().toString();
    }
    return oneDec.toString();
  }
}
