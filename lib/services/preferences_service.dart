import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/recipe.dart';

class PreferencesService {
  static const _kLocale = 'yummy_locale';
  static const _kUseMetric = 'yummy_use_metric';
  static const _kVegetarianMode = 'yummy_veg_mode';
  static const _kDarkMode = 'yummy_dark_mode';
  static const _kFavorites = 'yummy_favorites';
  static const _kShopping = 'yummy_shopping';

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  String get localeCode => _prefs?.getString(_kLocale) ?? 'en';
  Future<void> setLocaleCode(String code) async =>
      _prefs?.setString(_kLocale, code);

  bool get useMetric => _prefs?.getBool(_kUseMetric) ?? true;
  Future<void> setUseMetric(bool value) async =>
      _prefs?.setBool(_kUseMetric, value);

  bool get vegetarianMode => _prefs?.getBool(_kVegetarianMode) ?? false;
  Future<void> setVegetarianMode(bool value) async =>
      _prefs?.setBool(_kVegetarianMode, value);

  bool get darkMode => _prefs?.getBool(_kDarkMode) ?? false;
  Future<void> setDarkMode(bool value) async =>
      _prefs?.setBool(_kDarkMode, value);

  Set<String> get favoriteIds =>
      (_prefs?.getStringList(_kFavorites) ?? const []).toSet();
  Future<void> setFavoriteIds(Set<String> ids) async =>
      _prefs?.setStringList(_kFavorites, ids.toList());

  List<ShoppingItem> get shoppingItems {
    final raw = _prefs?.getString(_kShopping);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map>()
          .map((e) => ShoppingItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> setShoppingItems(List<ShoppingItem> items) async {
    final raw = jsonEncode(items.map((e) => e.toJson()).toList());
    await _prefs?.setString(_kShopping, raw);
  }
}
