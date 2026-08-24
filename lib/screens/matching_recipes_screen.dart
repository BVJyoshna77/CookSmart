import 'package:flutter/material.dart';
import '../data/dummy_data.dart';
import '../models/recipe.dart';
import '../widgets/recipe_card.dart';

class MatchingRecipesScreen extends StatelessWidget {
  final List<String> targetIngredients;

  const MatchingRecipesScreen({super.key, required this.targetIngredients});

  List<Recipe> get _rankedRecipes {
    if (targetIngredients.isEmpty) return [];

    final scoredRecipes = dummyRecipes.map((recipe) {
      int score = 0;
      for (final target in targetIngredients) {
        final lowerTarget = target.toLowerCase();
        if (recipe.ingredients.any((ing) => ing.toLowerCase().contains(lowerTarget))) {
          score++;
        }
      }
      return MapEntry(recipe, score);
    }).where((entry) => entry.value > 0).toList();

    // Sort by score descending
    scoredRecipes.sort((a, b) => b.value.compareTo(a.value));
    return scoredRecipes.map((e) => e.key).toList();
  }

  @override
  Widget build(BuildContext context) {
    final recipes = _rankedRecipes;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF131313),
        title: const Text('Matching Recipes'),
      ),
      body: recipes.isEmpty
          ? const Center(
              child: Text(
                'No recipes found matching these ingredients.',
                style: TextStyle(color: Color(0xFFDDC1AE), fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: recipes.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: RecipeCard(recipe: recipes[index]),
                );
              },
            ),
    );
  }
}
