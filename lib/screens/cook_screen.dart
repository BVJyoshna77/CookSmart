import 'package:flutter/material.dart';
import 'matching_recipes_screen.dart';

class CookScreen extends StatefulWidget {
  const CookScreen({super.key});

  @override
  State<CookScreen> createState() => _CookScreenState();
}

class _CookScreenState extends State<CookScreen> {
  final List<String> suggestions = ['Tomato', 'Cheese', 'Spinach', 'Olive Oil', 'Egg'];
  final Set<String> selectedSuggestions = {};
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _generateRecipe() {
    // Combine text input and selected chips
    final textInput = _controller.text;
    final parts = textInput.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    if (selectedSuggestions.isNotEmpty) {
      for (final suggestion in selectedSuggestions) {
        if (!parts.contains(suggestion)) {
          parts.add(suggestion);
        }
      }
    }

    // Push MatchingRecipesScreen with the ingredients
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MatchingRecipesScreen(targetIngredients: parts),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'What\'s in your kitchen?',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Stack(
            children: [
              Container(
                height: 120,
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF353534)),
                ),
                child: TextField(
                  controller: _controller,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    hintText: 'e.g., chicken, garlic, onions',
                    hintStyle: TextStyle(color: Color(0xFFDDC1AE)),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(16),
                  ),
                ),
              ),
              Positioned(
                bottom: 12,
                right: 12,
                child: Row(
                  children: const [
                    _IconButton(icon: Icons.mic),
                    SizedBox(width: 8),
                    _IconButton(icon: Icons.photo_camera),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Popular Suggestions',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: suggestions.map((suggestion) {
              final isSelected = selectedSuggestions.contains(suggestion);
              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      selectedSuggestions.remove(suggestion);
                    } else {
                      selectedSuggestions.add(suggestion);
                    }
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFFF8C00) : const Color(0xFF2A2A2A),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isSelected ? const Color(0xFFFF8C00) : const Color(0xFF353534),
                    ),
                  ),
                  child: Text(
                    suggestion,
                    style: TextStyle(
                      color: isSelected ? Colors.black : Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF8C00),
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _generateRecipe,
              child: const Text('Generate Recipe', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  final IconData icon;

  const _IconButton({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: const BoxDecoration(
        color: Color(0xFF393939),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }
}
