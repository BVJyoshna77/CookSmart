import 'package:flutter/material.dart';
import '../services/gemini_service.dart';
import 'recipe_screen.dart';

class IngredientSelectionScreen extends StatefulWidget {
  const IngredientSelectionScreen({super.key});

  @override
  State<IngredientSelectionScreen> createState() =>
      _IngredientSelectionScreenState();
}

class _IngredientSelectionScreenState
    extends State<IngredientSelectionScreen> {
  final TextEditingController _inputController = TextEditingController();

  final List<String> _ingredients = [];

  bool _isLoading = false;

  final List<String> _suggestions = [
    'Garlic',
    'Onion',
    'Tomato',
    'Avocado',
    'Salmon',
    'Chicken',
    'Rice',
    'Pasta',
    'Mango',
  ];

  void _addIngredient(String ingredient) {
    final clean = ingredient.trim();

    if (clean.isNotEmpty &&
        !_ingredients.contains(clean.toLowerCase())) {
      setState(() {
        _ingredients.add(clean.toLowerCase());
        _inputController.clear();
      });
    }
  }

  void _removeIngredient(String ingredient) {
    setState(() {
      _ingredients.remove(ingredient);
    });
  }

  Future<void> _generateRecipe() async {
    // Automatically add typed ingredient if user did not press +
    if (_inputController.text.trim().isNotEmpty) {
      _addIngredient(_inputController.text);
    }

    if (_ingredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one ingredient.'),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final generatedRecipe =
          await GeminiService.generateRecipe(_ingredients);

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RecipeScreen(
            recipe: generatedRecipe,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to generate recipe: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF131313),

      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.soup_kitchen,
              color: Color(0xFFFF8C00),
              size: 28,
            ),
            const SizedBox(width: 8),
            const Text(
              'CookSmart',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFFFF8C00),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF131313),
        elevation: 0,
        centerTitle: true,
      ),

      body: SafeArea(
        child: Column(
          children: [
            // =========================================================
            // SCROLLABLE CONTENT
            // =========================================================
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  20,
                  20,
                  20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ===================================================
                    // TITLE
                    // ===================================================
                    const Text(
                      'What do you have?',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'List your ingredients below and we\'ll find the perfect recipe.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFFB4B5B5),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // ===================================================
                    // INPUT ROW
                    // ===================================================
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _inputController,
                            onSubmitted: _addIngredient,
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                            decoration: InputDecoration(
                              hintText:
                                  'e.g. Chicken, Rice, Garlic',
                              hintStyle: const TextStyle(
                                color: Color(0xFF5A5A5A),
                              ),
                              filled: true,
                              fillColor: const Color(0xFF1C1B1B),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding:
                                  const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        InkWell(
                          onTap: () {
                            _addIngredient(
                              _inputController.text,
                            );
                          },
                          borderRadius:
                              BorderRadius.circular(12),
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF8C00),
                              borderRadius:
                                  BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.add,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // ===================================================
                    // YOUR INGREDIENTS
                    // ===================================================
                    if (_ingredients.isNotEmpty) ...[
                      const Text(
                        'Your Ingredients',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _ingredients.map(
                          (ingredient) {
                            return Chip(
                              label: Text(
                                ingredient,
                              ),
                              labelStyle: const TextStyle(
                                color: Colors.white,
                              ),
                              backgroundColor:
                                  const Color(0xFF1C1B1B),
                              deleteIcon: const Icon(
                                Icons.close,
                                size: 16,
                                color: Color(0xFFFF8C00),
                              ),
                              onDeleted: () {
                                _removeIngredient(
                                  ingredient,
                                );
                              },
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(20),
                                side: const BorderSide(
                                  color: Color(0xFF353534),
                                ),
                              ),
                            );
                          },
                        ).toList(),
                      ),

                      const SizedBox(height: 24),
                    ],

                    // ===================================================
                    // QUICK ADD SUGGESTIONS
                    // ===================================================
                    const Text(
                      'Quick Add Suggestions',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _suggestions.map(
                        (suggestion) {
                          return ActionChip(
                            label: Text(
                              '+ $suggestion',
                            ),
                            labelStyle: const TextStyle(
                              color: Color(0xFFFF8C00),
                            ),
                            backgroundColor:
                                Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(20),
                              side: const BorderSide(
                                color: Color(0xFF454747),
                              ),
                            ),
                            onPressed: () {
                              _addIngredient(
                                suggestion,
                              );
                            },
                          );
                        },
                      ).toList(),
                    ),

                    // Extra space at bottom of scrollable area
                    // so content doesn't touch the button.
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // ===========================================================
            // FIXED GENERATE RECIPE BUTTON
            // ===========================================================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(
                20,
                8,
                20,
                12,
              ),
              color: const Color(0xFF131313),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed:
                      _isLoading ? null : _generateRecipe,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        const Color(0xFFFF8C00),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        const Color(0xFF353534),
                    disabledForegroundColor:
                        const Color(0xFFB4B5B5),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(16),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child:
                              CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Generate Recipe',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}