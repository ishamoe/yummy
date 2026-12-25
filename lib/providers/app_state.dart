import 'dart:async';
import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../data/sample_recipes.dart';
import '../models/recipe.dart';
import '../services/auth_service.dart';
import '../services/firebase_bootstrap.dart';
import '../services/preferences_service.dart';
import '../services/recipe_service.dart';

class AppState extends ChangeNotifier {
  final PreferencesService _prefs;
  final RecipeService _recipeService;
  final AuthService _authService;

  StreamSubscription<List<Recipe>>? _recipesSub;
  StreamSubscription<User?>? _authSub;

  List<Recipe> _allRecipes = [];
  bool _isLoadingRecipes = true;
  String? _recipesError;

  String _localeCode = 'en';
  bool _useMetric = true;
  bool _vegetarianMode = false;
  bool _darkMode = false;
  Set<String> _favoriteIds = {};
  List<ShoppingItem> _shoppingItems = [];

  User? _currentUser;
  bool _isAdmin = false;
  bool _demoAdminSession = false;

  AppState({
    required PreferencesService prefs,
    required RecipeService recipeService,
    required AuthService authService,
  })  : _prefs = prefs,
        _recipeService = recipeService,
        _authService = authService;

  bool get isFirebaseOnline => FirebaseBootstrap.isReady;
  bool get isLoadingRecipes => _isLoadingRecipes;
  String? get recipesError => _recipesError;

  Locale get locale => Locale(_localeCode);
  String get localeCode => _localeCode;
  bool get useMetric => _useMetric;
  bool get vegetarianMode => _vegetarianMode;
  bool get darkMode => _darkMode;
  Set<String> get favoriteIds => _favoriteIds;
  List<ShoppingItem> get shoppingItems => List.unmodifiable(_shoppingItems);

  User? get currentUser => _currentUser;
  bool get isAdmin => _isAdmin || (!isFirebaseOnline && _demoAdminSession);
  bool get isDemoAdmin => !isFirebaseOnline && _demoAdminSession;

  /// Recipes filtered by global dietary preferences (Vegetarian Mode).
  List<Recipe> get visibleRecipes {
    if (!_vegetarianMode) return _allRecipes;
    return _allRecipes.where((r) => r.isVegetarian).toList();
  }

  /// Unfiltered list for Admin Dashboard.
  List<Recipe> get allRecipesAdmin => _allRecipes;

  Recipe? get featuredRecipe {
    final list = visibleRecipes;
    if (list.isEmpty) return null;
    final featured = list.where((r) => r.isFeatured).toList();
    return featured.isNotEmpty ? featured.first : list.first;
  }

  List<Recipe> get quickRecipes =>
      visibleRecipes.where((r) => r.totalTimeMinutes <= 30).toList();

  List<Recipe> get favoriteRecipes =>
      _allRecipes.where((r) => _favoriteIds.contains(r.id)).toList();

  Future<void> init() async {
    await _prefs.init();
    _localeCode = _prefs.localeCode;
    _useMetric = _prefs.useMetric;
    _vegetarianMode = _prefs.vegetarianMode;
    _darkMode = _prefs.darkMode;
    _favoriteIds = _prefs.favoriteIds;
    _shoppingItems = _prefs.shoppingItems;

    if (isFirebaseOnline) {
      _recipesSub = _recipeService.watchRecipes().listen(
        (recipes) {
          _allRecipes = recipes;
          _isLoadingRecipes = false;
          _recipesError = null;
          notifyListeners();
        },
        onError: (err) {
          _recipesError = err.toString();
          _isLoadingRecipes = false;
          notifyListeners();
        },
      );

      _authSub = _authService.authStateChanges.listen((user) async {
        _currentUser = user;
        _isAdmin = await _authService.isAdmin(user);
        notifyListeners();
      });
    } else {
      _allRecipes = List<Recipe>.from(sampleRecipes);
      _isLoadingRecipes = false;
    }

    notifyListeners();
  }

  @override
  void dispose() {
    _recipesSub?.cancel();
    _authSub?.cancel();
    super.dispose();
  }

  /// Pull-to-refresh and error-retry handler backed by a real Firestore fetch.
  Future<void> refreshRecipes() async {
    if (!isFirebaseOnline) {
      _recipesError = null;
      notifyListeners();
      return;
    }
    try {
      final fresh = await _recipeService.fetchRecipesOnce(forceServer: true);
      _allRecipes = fresh;
      _recipesError = null;
      _isLoadingRecipes = false;
      notifyListeners();
    } catch (e) {
      _recipesError = e.toString();
      _isLoadingRecipes = false;
      notifyListeners();
    }
  }

  // --- Preferences ---

  Future<void> setLocaleCode(String code) async {
    if (_localeCode == code) return;
    _localeCode = code;
    await _prefs.setLocaleCode(code);
    notifyListeners();
  }

  Future<void> setUseMetric(bool value) async {
    _useMetric = value;
    await _prefs.setUseMetric(value);
    notifyListeners();
  }

  Future<void> setVegetarianMode(bool value) async {
    _vegetarianMode = value;
    await _prefs.setVegetarianMode(value);
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    await _prefs.setDarkMode(value);
    notifyListeners();
  }

  // --- Favorites ---

  bool isFavorite(String recipeId) => _favoriteIds.contains(recipeId);

  Future<void> toggleFavorite(String recipeId) async {
    final next = Set<String>.from(_favoriteIds);
    if (next.contains(recipeId)) {
      next.remove(recipeId);
    } else {
      next.add(recipeId);
    }
    _favoriteIds = next;
    await _prefs.setFavoriteIds(_favoriteIds);
    notifyListeners();
  }

  // --- Shopping List ---

  Future<void> addShoppingItem(String text) async {
    final cleaned = text.trim();
    if (cleaned.isEmpty) return;
    final item = ShoppingItem(
      id: '${DateTime.now().microsecondsSinceEpoch}_${cleaned.hashCode}',
      text: cleaned,
    );
    _shoppingItems = [..._shoppingItems, item];
    await _prefs.setShoppingItems(_shoppingItems);
    notifyListeners();
  }

  Future<void> addIngredientsToShoppingList(List<String> lines) async {
    final now = DateTime.now().microsecondsSinceEpoch;
    final additions = <ShoppingItem>[];
    for (var i = 0; i < lines.length; i++) {
      final text = lines[i].trim();
      if (text.isEmpty) continue;
      additions.add(ShoppingItem(id: '${now}_$i', text: text));
    }
    _shoppingItems = [..._shoppingItems, ...additions];
    await _prefs.setShoppingItems(_shoppingItems);
    notifyListeners();
  }

  Future<void> toggleShoppingItem(String id) async {
    _shoppingItems = _shoppingItems
        .map((item) =>
            item.id == id ? item.copyWith(isChecked: !item.isChecked) : item)
        .toList();
    await _prefs.setShoppingItems(_shoppingItems);
    notifyListeners();
  }

  Future<void> removeShoppingItem(String id) async {
    _shoppingItems = _shoppingItems.where((item) => item.id != id).toList();
    await _prefs.setShoppingItems(_shoppingItems);
    notifyListeners();
  }

  Future<void> clearCheckedShoppingItems() async {
    _shoppingItems = _shoppingItems.where((item) => !item.isChecked).toList();
    await _prefs.setShoppingItems(_shoppingItems);
    notifyListeners();
  }

  // --- Auth & Admin ---

  Future<String?> signInAdmin(String email, String password) async {
    try {
      final cred = await _authService.signInWithEmail(
        email: email,
        password: password,
      );
      _currentUser = cred.user;
      _isAdmin = await _authService.isAdmin(cred.user);
      notifyListeners();
      if (!_isAdmin) {
        await _authService.signOut();
        return 'This account does not have admin permission in Firestore (admins/{uid}).';
      }
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Sign in failed.';
    } catch (e) {
      return e.toString();
    }
  }

  void enterDemoAdmin() {
    _demoAdminSession = true;
    notifyListeners();
  }

  Future<void> signOutAdmin() async {
    _demoAdminSession = false;
    _isAdmin = false;
    _currentUser = null;
    await _authService.signOut();
    notifyListeners();
  }

  // --- Recipe CRUD (Online Firestore or Demo Mode in-memory) ---

  Future<String> uploadRecipeImage(Uint8List bytes, String fileName) {
    return _recipeService.uploadRecipeImage(bytes: bytes, fileName: fileName);
  }

  Future<void> saveRecipe(Recipe recipe, {required bool isNew}) async {
    if (isFirebaseOnline) {
      if (isNew) {
        await _recipeService.createRecipe(recipe);
      } else {
        await _recipeService.updateRecipe(recipe);
      }
    } else {
      if (isNew) {
        final created = recipe.copyWith(
          id: 'demo_${DateTime.now().millisecondsSinceEpoch}',
        );
        _allRecipes = [created, ..._allRecipes];
      } else {
        _allRecipes = _allRecipes
            .map((r) => r.id == recipe.id ? recipe : r)
            .toList();
      }
      notifyListeners();
    }
  }

  Future<void> deleteRecipe(String recipeId) async {
    if (isFirebaseOnline) {
      await _recipeService.deleteRecipe(recipeId);
    } else {
      _allRecipes = _allRecipes.where((r) => r.id != recipeId).toList();
      notifyListeners();
    }
  }

  Future<void> seedSamplesToFirestore() async {
    if (isFirebaseOnline) {
      await _recipeService.seedSampleRecipes();
    } else {
      _allRecipes = List<Recipe>.from(sampleRecipes);
      notifyListeners();
    }
  }
}
