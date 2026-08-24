import 'dart:convert';
import 'package:http/http.dart' as http;
import '../env/env.dart';
import '../models/recipe.dart';

class GeminiService {
  static const String _recipeModel = 'gemini-3.6-flash';

  static Future<Recipe> generateRecipe(
    List<String> ingredients,
  ) async {
    final apiKey = Env.geminiApiKey;

    if (apiKey.isEmpty) {
      throw Exception('Gemini API Key is not set.');
    }

    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/'
      'models/$_recipeModel:generateContent',
    );

    final prompt = '''
You are an expert chef.

The user searched for or selected these ingredients:

${ingredients.join(', ')}

Create ONE delicious recipe using some or all of these ingredients.

You may use common pantry ingredients such as:
salt, pepper, oil, water and basic spices.

The recipe should be practical and suitable for cooking.

Return ONLY valid JSON.
Do not use Markdown.
Do not use ```json.
Do not add explanations outside the JSON.

Use exactly this structure:

{
  "id": "unique-recipe-id",
  "title": "Recipe Name",
  "time": "30 mins",
  "difficulty": "Easy",
  "servings": "2 servings",
  "categories": [
    "Dinner",
    "Quick"
  ],
  "ingredients": [
    "1 cup ingredient",
    "2 tablespoons ingredient"
  ],
  "instructions": [
    "Prepare the ingredients.",
    "Heat a pan and add oil.",
    "Add the ingredients and cook until done."
  ]
}
''';

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'x-goog-api-key': apiKey,
      },
      body: jsonEncode({
        'contents': [
          {
            'role': 'user',
            'parts': [
              {
                'text': prompt,
              },
            ],
          },
        ],
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Gemini API error ${response.statusCode}: ${response.body}',
      );
    }

    final data = jsonDecode(response.body);

    final candidates = data['candidates'];

    if (candidates is! List || candidates.isEmpty) {
      throw Exception('Gemini returned no recipe.');
    }

    final parts = candidates[0]['content']?['parts'];

    if (parts is! List || parts.isEmpty) {
      throw Exception('Gemini returned no recipe content.');
    }

    String recipeText = '';

    for (final part in parts) {
      if (part is Map && part['text'] != null) {
        recipeText = part['text'].toString();
        break;
      }
    }

    if (recipeText.isEmpty) {
      throw Exception('Gemini returned empty recipe text.');
    }

    String cleanJson = recipeText.trim();

    if (cleanJson.startsWith('```json')) {
      cleanJson = cleanJson.substring(7);
    } else if (cleanJson.startsWith('```')) {
      cleanJson = cleanJson.substring(3);
    }

    if (cleanJson.endsWith('```')) {
      cleanJson = cleanJson.substring(
        0,
        cleanJson.length - 3,
      );
    }

    cleanJson = cleanJson.trim();

    final parsedJson =
        jsonDecode(cleanJson) as Map<String, dynamic>;

    // Give every generated recipe a unique ID.
    parsedJson['id'] =
        DateTime.now().millisecondsSinceEpoch.toString();

    // IMPORTANT:
    // No AI image generation.
    // Empty imageUrl tells RecipeScreen to show
    // the spoon-and-fork placeholder.
    parsedJson['imageUrl'] = '';

    return Recipe.fromJson(parsedJson);
  }
}