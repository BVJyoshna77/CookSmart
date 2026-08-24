class Recipe {
  final String id;
  final String title;
  final String time;
  final String difficulty;
  final String imageUrl;
  final List<String> categories;
  final List<String> ingredients;
  final List<String> instructions;
  final String? servings;

  const Recipe({
    required this.id,
    required this.title,
    required this.time,
    required this.difficulty,
    required this.imageUrl,
    required this.categories,
    required this.ingredients,
    required this.instructions,
    this.servings,
  });

  factory Recipe.fromJson(
    Map<String, dynamic> json,
  ) {
    final image =
        json['imageUrl']?.toString().trim();

    return Recipe(
      id: json['id']?.toString() ??
          DateTime.now()
              .millisecondsSinceEpoch
              .toString(),

      title: json['title']?.toString() ??
          'AI Recipe',

      time: json['time']?.toString() ??
          'N/A',

      difficulty:
          json['difficulty']?.toString() ??
              'Medium',

      // No AI image.
      imageUrl:
          image != null && image.isNotEmpty
              ? image
              : '',

      servings:
          json['servings']?.toString(),

      categories:
          (json['categories']
                  as List<dynamic>?)
              ?.map(
                (e) => e.toString(),
              )
              .toList() ??
          ['AI Generated'],

      ingredients:
          (json['ingredients']
                  as List<dynamic>?)
              ?.map(
                (e) => e.toString(),
              )
              .toList() ??
          [],

      instructions:
          (json['instructions']
                  as List<dynamic>?)
              ?.map(
                (e) => e.toString(),
              )
              .toList() ??
          [],
    );
  }
}