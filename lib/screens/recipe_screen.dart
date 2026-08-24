import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../state/app_state.dart';

class RecipeScreen extends StatefulWidget {
  final Recipe recipe;

  const RecipeScreen({
    super.key,
    required this.recipe,
  });

  @override
  State<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends State<RecipeScreen> {
  late List<bool> ingredientChecks;

  @override
  void initState() {
    super.initState();

    ingredientChecks = List.generate(
      widget.recipe.ingredients.length,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Details'),
        backgroundColor: const Color(0xFF131313),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // =========================================================
            // RECIPE IMAGE / PLACEHOLDER
            // =========================================================

            _buildRecipeImage(),

            // =========================================================
            // RECIPE INFORMATION
            // =========================================================

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    widget.recipe.title,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFFB77D),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // =====================================================
                  // TIME / DIFFICULTY / SERVINGS
                  // =====================================================

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [

                        const Icon(
                          Icons.timer,
                          size: 16,
                          color: Color(0xFFDDC1AE),
                        ),

                        const SizedBox(width: 4),

                        Text(
                          'Time: ${widget.recipe.time}',
                          style: const TextStyle(
                            color: Color(0xFFDDC1AE),
                          ),
                        ),

                        const SizedBox(width: 16),

                        const Icon(
                          Icons.bar_chart,
                          size: 16,
                          color: Color(0xFFFF8C00),
                        ),

                        const SizedBox(width: 4),

                        Text(
                          widget.recipe.difficulty,
                          style: const TextStyle(
                            color: Color(0xFFFF8C00),
                          ),
                        ),

                        if (widget.recipe.servings != null) ...[
                          const SizedBox(width: 16),

                          const Icon(
                            Icons.people,
                            size: 16,
                            color: Color(0xFFDDC1AE),
                          ),

                          const SizedBox(width: 4),

                          Text(
                            widget.recipe.servings!,
                            style: const TextStyle(
                              color: Color(0xFFDDC1AE),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const Divider(
                    color: Color(0xFF353534),
                    height: 32,
                  ),

                  // =====================================================
                  // INGREDIENTS
                  // =====================================================

                  const Text(
                    'Ingredients',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  ...widget.recipe.ingredients
                      .asMap()
                      .entries
                      .map(
                    (entry) {
                      return _buildIngredientCheckbox(
                        entry.key,
                        entry.value,
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  // =====================================================
                  // COOKING INSTRUCTIONS
                  // =====================================================

                  const Text(
                    'Cooking Instructions',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  ...widget.recipe.instructions
                      .asMap()
                      .entries
                      .map(
                    (entry) {
                      return _buildInstructionStep(
                        entry.key + 1,
                        entry.value,
                      );
                    },
                  ),

                  const SizedBox(height: 32),

                  // =====================================================
                  // SAVE RECIPE BUTTON
                  // =====================================================

                  ListenableBuilder(
                    listenable: appState,
                    builder: (context, _) {
                      final isSaved =
                          appState.isSaved(widget.recipe.id);

                      return SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isSaved
                                ? const Color(0xFF353534)
                                : const Color(0xFFFF8C00),

                            foregroundColor: isSaved
                                ? Colors.white
                                : Colors.black,

                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(12),
                            ),
                          ),

                          onPressed: () {
                            appState.toggleSavedRecipe(
                              widget.recipe,
                            );
                          },

                          icon: Icon(
                            isSaved
                                ? Icons.bookmark
                                : Icons.bookmark_add,
                          ),

                          label: Text(
                            isSaved
                                ? 'Saved to Recipes'
                                : 'Save Recipe',

                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===============================================================
  // RECIPE IMAGE
  // ===============================================================

  Widget _buildRecipeImage() {
    // Gemini-generated recipes will have an empty imageUrl.
    // Show placeholder instead of trying to load an image.
    if (widget.recipe.imageUrl.isEmpty) {
      return _buildRecipePlaceholder();
    }

    // Existing recipes with online images.
    if (widget.recipe.imageUrl.startsWith('http')) {
      return Image.network(
        widget.recipe.imageUrl,
        height: 250,
        width: double.infinity,
        fit: BoxFit.cover,

        // If network image fails, show placeholder.
        errorBuilder: (context, error, stackTrace) {
          return _buildRecipePlaceholder();
        },
      );
    }

    // Existing recipes using local assets.
    return Image.asset(
      widget.recipe.imageUrl,
      height: 250,
      width: double.infinity,
      fit: BoxFit.cover,

      // If asset image fails, show placeholder.
      errorBuilder: (context, error, stackTrace) {
        return _buildRecipePlaceholder();
      },
    );
  }

  // ===============================================================
  // RECIPE PLACEHOLDER
  // ===============================================================

  Widget _buildRecipePlaceholder() {
    return Container(
      height: 250,
      width: double.infinity,
      color: const Color(0xFF353534),
      child: const Center(
        child: Icon(
          Icons.restaurant,
          size: 90,
          color: Color(0xFFFF8C00),
        ),
      ),
    );
  }

  // ===============================================================
  // INGREDIENT CHECKBOX
  // ===============================================================

  Widget _buildIngredientCheckbox(
    int index,
    String text,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),

      decoration: BoxDecoration(
        color: const Color(0xFF1C1B1B),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFF353534),
        ),
      ),

      child: CheckboxListTile(
        title: Text(
          text,
          style: TextStyle(
            decoration: ingredientChecks[index]
                ? TextDecoration.lineThrough
                : null,

            color: ingredientChecks[index]
                ? const Color(0xFF777777)
                : Colors.white,
          ),
        ),

        value: ingredientChecks[index],

        activeColor: const Color(0xFFFF8C00),

        checkColor: Colors.black,

        onChanged: (value) {
          setState(() {
            ingredientChecks[index] =
                value ?? false;
          });
        },
      ),
    );
  }

  // ===============================================================
  // COOKING INSTRUCTION STEP
  // ===============================================================

  Widget _buildInstructionStep(
    int step,
    String instruction,
  ) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 12.0,
      ),

      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          Container(
            width: 32,
            height: 32,

            decoration: BoxDecoration(
              color: const Color(0xFF353534),
              shape: BoxShape.circle,

              border: Border.all(
                color: const Color(0xFF454747),
              ),
            ),

            alignment: Alignment.center,

            child: Text(
              step.toString(),

              style: const TextStyle(
                color: Color(0xFFFF8C00),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(
                top: 4.0,
              ),

              child: Text(
                instruction,

                style: const TextStyle(
                  color: Color(0xFFDDC1AE),
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}