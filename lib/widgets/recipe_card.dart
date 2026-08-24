import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../state/app_state.dart';
import '../screens/recipe_screen.dart';

class RecipeCard extends StatelessWidget {
  final Recipe recipe;

  const RecipeCard({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => RecipeScreen(recipe: recipe)),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF2C2C2C)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                recipe.imageUrl.startsWith('http')
                    ? Image.network(
                        recipe.imageUrl,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Container(height: 200, color: const Color(0xFF353534)),
                      )
                    : Image.asset(
                        recipe.imageUrl,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Container(height: 200, color: const Color(0xFF353534)),
                      ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: ListenableBuilder(
                    listenable: appState,
                    builder: (context, _) {
                      final isSaved = appState.isSaved(recipe.id);
                      return Container(
                        decoration: const BoxDecoration(
                          color: Colors.black45,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          padding: const EdgeInsets.all(8),
                          constraints: const BoxConstraints(),
                          iconSize: 20,
                          icon: Icon(
                            isSaved ? Icons.bookmark : Icons.bookmark_border,
                            color: isSaved ? const Color(0xFFFF8C00) : Colors.white,
                          ),
                          onPressed: () => appState.toggleSaved(recipe.id),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.schedule, size: 16, color: Color(0xFFDDC1AE)),
                      const SizedBox(width: 4),
                      Text(recipe.time, style: const TextStyle(color: Color(0xFFDDC1AE), fontSize: 12)),
                      const SizedBox(width: 16),
                      const Icon(Icons.speed, size: 16, color: Color(0xFFDDC1AE)),
                      const SizedBox(width: 4),
                      Text(recipe.difficulty, style: const TextStyle(color: Color(0xFFDDC1AE), fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
