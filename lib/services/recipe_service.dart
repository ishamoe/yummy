import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../data/sample_recipes.dart';
import '../models/recipe.dart';
import 'firebase_bootstrap.dart';

/// Handles all recipe reading/writing.
/// Automatically switches between live Firestore and local Demo Mode.
class RecipeService {
  static const String _collection = 'recipes';

  CollectionReference<Map<String, dynamic>> get _recipesRef =>
      FirebaseFirestore.instance.collection(_collection);

  /// Real-time stream of recipes ordered newest first.
  Stream<List<Recipe>> watchRecipes() {
    if (!FirebaseBootstrap.isReady) {
      return Stream.value(List<Recipe>.from(sampleRecipes));
    }
    return _recipesRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(Recipe.fromFirestore).toList());
  }

  /// Forces a fresh server read (used by pull-to-refresh and error retry).
  Future<List<Recipe>> fetchRecipesOnce({bool forceServer = false}) async {
    if (!FirebaseBootstrap.isReady) {
      return List<Recipe>.from(sampleRecipes);
    }
    final snap = await _recipesRef
        .orderBy('createdAt', descending: true)
        .get(GetOptions(source: forceServer ? Source.server : Source.serverAndCache));
    return snap.docs.map(Recipe.fromFirestore).toList();
  }

  Future<String> createRecipe(Recipe recipe) async {
    final doc = await _recipesRef.add(recipe.toFirestore());
    return doc.id;
  }

  Future<void> updateRecipe(Recipe recipe) async {
    await _recipesRef.doc(recipe.id).set(
          recipe.toFirestore(),
          SetOptions(merge: true),
        );
  }

  Future<void> deleteRecipe(String recipeId) async {
    await _recipesRef.doc(recipeId).delete();
  }

  /// Uploads an image picked from gallery/camera to Firebase Storage and
  /// returns the public download URL.
  Future<String> uploadRecipeImage({
    required Uint8List bytes,
    required String fileName,
  }) async {
    if (!FirebaseBootstrap.isReady) {
      throw StateError('Firebase Storage is not configured yet.');
    }
    final sanitized = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final ref = FirebaseStorage.instance
        .ref()
        .child('recipes/${DateTime.now().millisecondsSinceEpoch}_$sanitized');
    final task = await ref.putData(
      bytes,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return task.ref.getDownloadURL();
  }

  /// Seeds starter sample recipes into Firestore (Admin only).
  Future<void> seedSampleRecipes() async {
    final batch = FirebaseFirestore.instance.batch();
    for (final recipe in sampleRecipes) {
      final ref = _recipesRef.doc(recipe.id);
      batch.set(ref, recipe.toFirestore(), SetOptions(merge: true));
    }
    await batch.commit();
  }
}
