import 'package:flutter/material.dart';
import '../data/dummy_data.dart';
import '../models/recipe.dart';
import '../state/app_state.dart';
import '../widgets/recipe_card.dart';
import 'recipe_screen.dart';
import 'ingredient_selection_screen.dart';

class HomeScreen extends StatefulWidget {
  final String? initialSearch;

  const HomeScreen({super.key, this.initialSearch});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late TextEditingController _searchController;
  String _searchQuery = '';
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialSearch ?? '');
    _searchQuery = _searchController.text;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Recipe> get _filteredRecipes {
    return dummyRecipes.where((recipe) {
      final query = _searchQuery.toLowerCase().replaceAll(' ', '');
      final matchesSearch = query.isEmpty ||
          recipe.title.toLowerCase().replaceAll(' ', '').contains(query) ||
          recipe.ingredients.any((i) => i.toLowerCase().replaceAll(' ', '').contains(query)) ||
          recipe.categories.any((c) => c.toLowerCase().replaceAll(' ', '').contains(query));

      final matchesCategory = _selectedCategory == null ||
          recipe.categories.contains(_selectedCategory);

      return matchesSearch && matchesCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final recipes = _filteredRecipes;

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        // Search
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF2C2C2C)),
          ),
          child: TextField(
            controller: _searchController,
            onChanged: (val) {
              setState(() {
                _searchQuery = val;
              });
            },
            decoration: const InputDecoration(
              hintText: 'Search recipes, ingredients...',
              hintStyle: TextStyle(color: Color(0xFFDDC1AE)),
              prefixIcon: Icon(Icons.search, color: Color(0xFFDDC1AE)),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        const SizedBox(height: 24),
        

        // Categories
        const Text(
          'Categories',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 100,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _CategoryItem(
                icon: Icons.restaurant_menu,
                label: 'All',
                isSelected: _selectedCategory == null,
                onTap: () => _toggleCategory('All'),
              ),
              _CategoryItem(
                icon: Icons.egg_alt,
                label: 'Breakfast',
                isSelected: _selectedCategory == 'Breakfast',
                onTap: () => _toggleCategory('Breakfast'),
              ),
              _CategoryItem(
                icon: Icons.lunch_dining,
                label: 'Lunch',
                isSelected: _selectedCategory == 'Lunch',
                onTap: () => _toggleCategory('Lunch'),
              ),
              _CategoryItem(
                icon: Icons.dinner_dining,
                label: 'Dinner',
                isSelected: _selectedCategory == 'Dinner',
                onTap: () => _toggleCategory('Dinner'),
              ),
              _CategoryItem(
                icon: Icons.tapas,
                label: 'Snacks',
                isSelected: _selectedCategory == 'Snacks',
                onTap: () => _toggleCategory('Snacks'),
              ),
              _CategoryItem(
                icon: Icons.cake,
                label: 'Desserts',
                isSelected: _selectedCategory == 'Desserts',
                onTap: () => _toggleCategory('Desserts'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        
        // Chef's Pick Carousel
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              recipes.isEmpty ? 'No recipes found' : 'Chef\'s Pick',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (recipes.isNotEmpty)
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AllRecipesScreen(),
                    ),
                  );
                },
                child: const Text(
                  'View All',
                  style: TextStyle(
                    color: Color(0xFFFF8C00),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (recipes.isNotEmpty) _HeroCarousel(recipes: recipes.take(3).toList()),
        
        const SizedBox(height: 32),
        
        // Featured Recipes Horizontal List
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Text(
              'Featured Recipes',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (recipes.isNotEmpty)
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AllRecipesScreen(),
                    ),
                  );
                },
                child: const Text(
                  'See All',
                  style: TextStyle(
                    color: Color(0xFFFF8C00),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (recipes.isNotEmpty)
          SizedBox(
            height: 250,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: recipes.length,
              itemBuilder: (context, index) {
                // Pick recipes slightly offset so they aren't the exact same as Chef's Pick
                final recipe = recipes[(index + 1) % recipes.length];
                return Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: SizedBox(
                    width: 200,
                    child: _HorizontalRecipeCard(recipe: recipe),
                  ),
                );
              },
            ),
          ),
        
        const SizedBox(height: 32),
        
        // All Recipes List
        if (recipes.length > 3)
          const Text(
            'More Recipes',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        if (recipes.length > 3) const SizedBox(height: 16),
        ...recipes.skip(3).map((recipe) => Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: RecipeCard(recipe: recipe),
            )),
            
        const SizedBox(height: 16),
        // Kitchen Card (Footer)
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    const IngredientSelectionScreen(),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFF2C2C2C),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'What\'s in your kitchen?',
                        style: TextStyle(
                          color: Color(0xFFFF8C00),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'List your ingredients and we\'ll find the perfect recipe for you.',
                        style: TextStyle(
                          color: Color(0xFFDDC1AE),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF8C00),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Find Recipes',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                const Icon(
                  Icons.kitchen,
                  size: 64,
                  color: Color(0xFF353534),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
      
    void _toggleCategory(String category) {
      setState(() {
        if (category == 'All') {
          _selectedCategory = null;
        } else if (_selectedCategory == category) {
          _selectedCategory = null;
        } else {
          _selectedCategory = category;
       }
     });
  }
}

class _CategoryItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF353534) : const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? const Color(0xFFFF8C00) : const Color(0xFF2C2C2C)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFFFF8C00), size: 32),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _HeroCarousel extends StatefulWidget {
  final List<Recipe> recipes;
  const _HeroCarousel({required this.recipes});
  
  @override
  State<_HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<_HeroCarousel> {
  final PageController _pageController = PageController();
  
  @override
  Widget build(BuildContext context) {
    if (widget.recipes.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 240,
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: widget.recipes.length,
            itemBuilder: (context, index) {
              return _CarouselSlide(recipe: widget.recipes[index]);
            },
          ),
          // Left Arrow
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              icon: const Icon(Icons.chevron_left, color: Colors.white, size: 36),
              onPressed: () => _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut),
            ),
          ),
          // Right Arrow
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              icon: const Icon(Icons.chevron_right, color: Colors.white, size: 36),
              onPressed: () => _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut),
            ),
          ),
        ],
      ),
    );
  }
}

class _CarouselSlide extends StatelessWidget {
  final Recipe recipe;
  const _CarouselSlide({required this.recipe});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => RecipeScreen(recipe: recipe)));
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          image: DecorationImage(
            image: recipe.imageUrl.startsWith('http') ? NetworkImage(recipe.imageUrl) : AssetImage(recipe.imageUrl) as ImageProvider,
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [Colors.black.withOpacity(0.9), Colors.transparent],
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _Badge(icon: Icons.schedule, text: recipe.time),
                  const SizedBox(width: 8),
                  const _Badge(icon: Icons.star, text: '4.9'), // Mock rating
                  const Spacer(),
                  ListenableBuilder(
                    listenable: appState,
                    builder: (context, _) {
                      final isSaved = appState.isSaved(recipe.id);
                      return IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: Icon(
                          isSaved ? Icons.bookmark : Icons.bookmark_border,
                          color: isSaved ? const Color(0xFFFF8C00) : Colors.white,
                          size: 28,
                        ),
                        onPressed: () => appState.toggleSaved(recipe.id),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                recipe.title,
                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => RecipeScreen(recipe: recipe)));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF8C00),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                ),
                child: const Text('Start Cooking', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Badge({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFFDDC1AE)),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _HorizontalRecipeCard extends StatelessWidget {
  final Recipe recipe;

  const _HorizontalRecipeCard({required this.recipe});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => RecipeScreen(recipe: recipe)));
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(16),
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
                        height: 120,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Container(height: 120, color: const Color(0xFF353534)),
                      )
                    : Image.asset(
                        recipe.imageUrl,
                        height: 120,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Container(height: 120, color: const Color(0xFF353534)),
                      ),
                Positioned(
                  top: 8,
                  right: 8,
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
                          padding: const EdgeInsets.all(6),
                          constraints: const BoxConstraints(),
                          iconSize: 18,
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
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.schedule, size: 14, color: Color(0xFFDDC1AE)),
                      const SizedBox(width: 4),
                      Text(recipe.time, style: const TextStyle(color: Color(0xFFDDC1AE), fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.speed, size: 14, color: Color(0xFFDDC1AE)),
                      const SizedBox(width: 4),
                      Text(recipe.difficulty, style: const TextStyle(color: Color(0xFFDDC1AE), fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.local_fire_department, size: 14, color: Color(0xFFFF8C00)),
                      const SizedBox(width: 4),
                      const Text('320 kcal', style: TextStyle(color: Color(0xFFFF8C00), fontSize: 12)),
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
class AllRecipesScreen extends StatelessWidget {
const AllRecipesScreen({super.key});

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: const Text('All Recipes'),
backgroundColor: const Color(0xFF131313),
elevation: 0,
),
body: ListView.builder(
padding: const EdgeInsets.all(16),
itemCount: dummyRecipes.length,
itemBuilder: (context, index) {
final recipe = dummyRecipes[index];

return Padding(
padding: const EdgeInsets.only(bottom: 16),
child: RecipeCard(recipe: recipe),
);
},
),
);
}
    }
