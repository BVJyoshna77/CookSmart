import 'package:flutter/foundation.dart';
import '../models/recipe.dart';

class AppState extends ChangeNotifier {
  // Saved recipe IDs.
  final Set<String> _savedRecipeIds = {};

  // Complete recipe objects.
  // This allows AI-generated recipes to appear
  // in the Saved screen.
  final Map<String, Recipe> _savedRecipeObjects = {};

  // ============================================================
  // CHECK WHETHER A RECIPE IS SAVED
  // ============================================================

  bool isSaved(String id) {
    return _savedRecipeIds.contains(id);
  }

  // ============================================================
  // EXISTING SAVE FUNCTION
  // Used by your existing dummy recipes.
  // ============================================================

  void toggleSaved(String id) {
    if (_savedRecipeIds.contains(id)) {
      _savedRecipeIds.remove(id);
    } else {
      _savedRecipeIds.add(id);
    }

    notifyListeners();
  }

  // ============================================================
  // SAVE / UNSAVE A COMPLETE RECIPE
  // Used by AI-generated recipes and SavedScreen.
  // ============================================================

  void toggleSavedRecipe(Recipe recipe) {
    final String id = recipe.id;

    if (_savedRecipeIds.contains(id)) {
      _savedRecipeIds.remove(id);
      _savedRecipeObjects.remove(id);
    } else {
      _savedRecipeIds.add(id);
      _savedRecipeObjects[id] = recipe;
    }

    notifyListeners();
  }

  // ============================================================
  // GET COMPLETE SAVED AI RECIPES
  // ============================================================

  List<Recipe> get savedRecipeObjects {
    return _savedRecipeObjects.values.toList();
  }
}

// ============================================================
// GLOBAL APP STATE
// ============================================================

final AppState appState = AppState();