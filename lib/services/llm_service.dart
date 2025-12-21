import 'dart:convert';
import 'package:http/http.dart' as http;

/// LLM Service for generating words using OpenRouter API
///
/// This service generates related and random words for the anagram game
/// using Google Gemini via OpenRouter.
class LLMService {
  // IMPORTANT: Replace with your actual OpenRouter API key
  static const String _apiKey = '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';
  static const String _apiUrl = 'https://openrouter.ai/api/v1/chat/completions';
  static const String _model = 'google/gemini-2.5-flash';

  static const int numRelatedWords = 3;
  static const int numRandomWords = 2;
  static const int totalWords = numRelatedWords + numRandomWords;

  /// Generate words based on a topic and the question asked
  /// Returns a list of 5 words (3 related, 2 random)
  static Future<List<String>> generateWords(String topic, String question) async {
    // For development/testing without API key
    if (_apiKey == 'YOUR_OPENROUTER_API_KEY_HERE' || _apiKey.isEmpty) {
      print('WARNING: Using mock words. Set your OpenRouter API key in llm_service.dart');
      return _generateMockWords(topic);
    }

    try {
      final String prompt = '''The user was asked: "$question"
      Their answer was: "$topic"
      Based on this context, generate a total of $totalWords single words with minimum of 6 letters and maximum of 8 letters: exactly $numRelatedWords of them strongly related to the topic "$topic", and exactly $numRandomWords completely random and unrelated.
Return only a flat list of lowercase words separated by a comma and a space (no brackets, bullets, numbering or explanations).
Example output for the question 'What is your favorite dish' and the submitted topic 'Italian cuisine': tiramisu, focaccia, linguini, cricketer, software''';

      final Map<String, dynamic> requestBody = {
        'model': _model,
        'messages': [
          {'role': 'user', 'content': prompt}
        ],
        'temperature': 0.5,
        'max_tokens': 100,
      };

      final http.Response response = await http.post(
        Uri.parse(_apiUrl),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'HTTP-Referer': 'http://localhost',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body) as Map<String, dynamic>;
        final String text = data['choices'][0]['message']['content'] as String;

        // Parse the response
        final List<String> words = text
            .split(',')
            .map((String word) => word.trim().toLowerCase().replaceAll(RegExp(r'[^a-z]'), ''))
            .where((String word) => word.isNotEmpty)
            .toList();

        print('LLM generated words: $words');

        // Ensure we have exactly the right number of words
        if (words.length < totalWords) {
          print('Warning: LLM returned fewer words than expected. Padding with fallback words.');
          while (words.length < totalWords) {
            words.add(_getFallbackWord(words.length));
          }
        } else if (words.length > totalWords) {
          print('Warning: LLM returned more words than expected. Truncating.');
          return words.sublist(0, totalWords);
        }

        return words;
      } else {
        print('API Error: ${response.statusCode} - ${response.body}');
        return _generateMockWords(topic);
      }
    } catch (e) {
      print('Error calling LLM API: $e');
      return _generateMockWords(topic);
    }
  }

  /// Generate mock words for testing (when API key is not set)
  static List<String> _generateMockWords(String topic) {
    // Create related words based on common topics
    final Map<String, List<String>> topicWords = {
      'pizza': ['cheese', 'tomato', 'italian'],
      'reading': ['book', 'library', 'novel'],
      'beach': ['sand', 'ocean', 'waves'],
      'music': ['song', 'melody', 'rhythm'],
      'coffee': ['bean', 'espresso', 'latte'],
      'movie': ['film', 'cinema', 'screen'],
      'default': ['word', 'puzzle', 'game'],
    };

    final List<String> randomWords = [
      'apple', 'cricket', 'software', 'cloud', 'window',
      'bridge', 'hammer', 'forest', 'planet', 'rocket'
    ];

    // Get related words
    final String normalizedTopic = topic.toLowerCase();
    final List<String> related = topicWords[normalizedTopic] ??
        topicWords['default']!;

    // Pick 3 related words
    final List<String> selectedRelated = related.take(3).toList();

    // Pick 2 random words
    randomWords.shuffle();
    final List<String> selectedRandom = randomWords.take(2).toList();

    final List<String> result = [...selectedRelated, ...selectedRandom];
    result.shuffle(); // Mix them up

    print('Using mock words: $result');
    return result;
  }

  /// Get fallback word when LLM doesn't return enough
  static String _getFallbackWord(int index) {
    final List<String> fallbackWords = [
      'word', 'puzzle', 'game', 'brain', 'think',
      'solve', 'challenge', 'test', 'play', 'fun'
    ];
    return fallbackWords[index % fallbackWords.length];
  }
}