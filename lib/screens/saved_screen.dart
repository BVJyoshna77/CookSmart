import 'package:flutter/material.dart';
import '../data/dummy_data.dart';
import '../models/recipe.dart';
import '../state/app_state.dart';
import 'recipe_screen.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        // ------------------------------------------------------------
        // EXISTING DUMMY RECIPES
        // This does NOT change your dummy data.
        // ------------------------------------------------------------

        final dummySavedRecipes = dummyRecipes
            .where((recipe) => appState.isSaved(recipe.id))
            .toList();

        // ------------------------------------------------------------
        // AI-GENERATED SAVED RECIPES
        // ------------------------------------------------------------

        final generatedSavedRecipes =
            appState.savedRecipeObjects;

        // ------------------------------------------------------------
        // COMBINE DUMMY + AI SAVED RECIPES
        // ------------------------------------------------------------

        final Map<String, Recipe> allSavedRecipes = {};

        for (final recipe in dummySavedRecipes) {
          allSavedRecipes[recipe.id] = recipe;
        }

        for (final recipe in generatedSavedRecipes) {
          allSavedRecipes[recipe.id] = recipe;
        }

        final savedRecipes =
            allSavedRecipes.values.toList();

        // ------------------------------------------------------------
        // SAVED RECIPES UI
        // ------------------------------------------------------------

        return ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            const Text(
              'Saved Recipes',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            // No saved recipes
            if (savedRecipes.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 32.0),
                child: Center(
                  child: Text(
                    'No saved recipes yet.',
                    style: TextStyle(
                      color: Color(0xFFDDC1AE),
                      fontSize: 16,
                    ),
                  ),
                ),
              ),

            // Saved recipes
            ...savedRecipes.map(
              (recipe) => Padding(
                padding: const EdgeInsets.only(
                  bottom: 16.0,
                ),
                child: _buildSavedRecipeCard(
                  context,
                  recipe,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ================================================================
  // SAVED RECIPE CARD
  // ================================================================

  Widget _buildSavedRecipeCard(
    BuildContext context,
    Recipe recipe,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => RecipeScreen(
              recipe: recipe,
            ),
          ),
        );
      },

      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFF2C2C2C),
          ),
        ),

        clipBehavior: Clip.antiAlias,

        child: Row(
          children: [
            // --------------------------------------------------------
            // IMAGE / PLACEHOLDER
            // --------------------------------------------------------

            _buildRecipeImage(recipe),

            // --------------------------------------------------------
            // RECIPE INFORMATION
            // --------------------------------------------------------

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12.0),

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Text(
                      recipe.title,

                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),

                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'View Recipe',
                      style: TextStyle(
                        color: Color(0xFFFF8C00),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // --------------------------------------------------------
            // BOOKMARK
            // --------------------------------------------------------

            IconButton(
              icon: const Icon(
                Icons.bookmark,
                color: Color(0xFFFF8C00),
              ),

              onPressed: () {
                appState.toggleSavedRecipe(recipe);
              },
            ),
          ],
        ),
      ),
    );
  }

  // ================================================================
  // RECIPE IMAGE
  // ================================================================

  Widget _buildRecipeImage(Recipe recipe) {
    // AI-generated recipe without an image.
    if (recipe.imageUrl.isEmpty) {
      return _buildImagePlaceholder();
    }

    // Existing online recipe image.
    if (recipe.imageUrl.startsWith('http')) {
      return Image.network(
        recipe.imageUrl,
        width: 100,
        height: 100,
        fit: BoxFit.cover,

        errorBuilder:
            (context, error, stackTrace) {
          return _buildImagePlaceholder();
        },
      );
    }

    // Existing local recipe image.
    return Image.asset(
      recipe.imageUrl,
      width: 100,
      height: 100,
      fit: BoxFit.cover,

      errorBuilder:
          (context, error, stackTrace) {
        return _buildImagePlaceholder();
      },
    );
  }

  // ================================================================
  // IMAGE PLACEHOLDER
  // ================================================================

  Widget _buildImagePlaceholder() {
    return Container(
      width: 100,
      height: 100,
      color: const Color(0xFF353534),

      child: const Center(
        child: Icon(
          Icons.restaurant,
          size: 42,
          color: Color(0xFFFF8C00),
        ),
      ),
    );
  }
}