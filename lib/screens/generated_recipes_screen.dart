import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../widgets/recipe_card.dart';

class GeneratedRecipesScreen extends StatelessWidget {
  final List<Recipe> recipes;
  final String query;

  const GeneratedRecipesScreen({
    super.key,
    required this.recipes,
    required this.query,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Generated Recipes', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFF8C00))),
        backgroundColor: const Color(0xFF131313),
        elevation: 0,
      ),
      body: recipes.isEmpty
          ? const Center(
              child: Text(
                'No recipes found',
                style: TextStyle(fontSize: 18, color: Color(0xFFDDC1AE)),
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
