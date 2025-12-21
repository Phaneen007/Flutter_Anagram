import 'dart:math';

/// Similarity Calculator Utility
/// 
/// Provides multiple string similarity algorithms for analyzing
/// how close user guesses are to the correct answer.
class SimilarityCalculator {
  
  /// Calculate Levenshtein Distance (Edit Distance)
  /// Returns the minimum number of single-character edits needed
  /// to change one word into another
  static int levenshteinDistance(String s1, String s2) {
    s1 = s1.toLowerCase();
    s2 = s2.toLowerCase();
    
    if (s1 == s2) return 0;
    if (s1.isEmpty) return s2.length;
    if (s2.isEmpty) return s1.length;

    List<List<int>> matrix = List.generate(
      s1.length + 1,
      (i) => List.filled(s2.length + 1, 0),
    );

    for (int i = 0; i <= s1.length; i++) {
      matrix[i][0] = i;
    }
    for (int j = 0; j <= s2.length; j++) {
      matrix[0][j] = j;
    }

    for (int i = 1; i <= s1.length; i++) {
      for (int j = 1; j <= s2.length; j++) {
        int cost = (s1[i - 1] == s2[j - 1]) ? 0 : 1;
        matrix[i][j] = min(
          min(matrix[i - 1][j] + 1, matrix[i][j - 1] + 1),
          matrix[i - 1][j - 1] + cost,
        );
      }
    }

    return matrix[s1.length][s2.length];
  }

  /// Normalize Levenshtein Distance to 0-1 range
  /// 0 = completely different, 1 = identical
  static double normalizedLevenshtein(String s1, String s2) {
    int distance = levenshteinDistance(s1, s2);
    int maxLength = max(s1.length, s2.length);
    
    if (maxLength == 0) return 1.0;
    
    return 1.0 - (distance / maxLength);
  }

  /// Calculate Jaro-Winkler Similarity
  /// Returns a score between 0 and 1, where 1 is an exact match
  /// Good for comparing short strings like names
  static double jaroWinklerSimilarity(String s1, String s2) {
    s1 = s1.toLowerCase();
    s2 = s2.toLowerCase();
    
    if (s1 == s2) return 1.0;
    if (s1.isEmpty || s2.isEmpty) return 0.0;

    // Calculate Jaro similarity first
    double jaroSim = _jaroSimilarity(s1, s2);
    
    // Calculate common prefix length (up to 4 characters)
    int prefixLength = 0;
    int minLength = min(min(s1.length, s2.length), 4);
    
    for (int i = 0; i < minLength; i++) {
      if (s1[i] == s2[i]) {
        prefixLength++;
      } else {
        break;
      }
    }

    // Jaro-Winkler scaling factor
    const double scalingFactor = 0.1;
    
    return jaroSim + (prefixLength * scalingFactor * (1.0 - jaroSim));
  }

  /// Helper method to calculate Jaro Similarity
  static double _jaroSimilarity(String s1, String s2) {
    int len1 = s1.length;
    int len2 = s2.length;
    
    if (len1 == 0 && len2 == 0) return 1.0;
    if (len1 == 0 || len2 == 0) return 0.0;

    int matchDistance = (max(len1, len2) ~/ 2) - 1;
    matchDistance = max(matchDistance, 0);

    List<bool> s1Matches = List.filled(len1, false);
    List<bool> s2Matches = List.filled(len2, false);

    int matches = 0;
    int transpositions = 0;

    // Find matches
    for (int i = 0; i < len1; i++) {
      int start = max(0, i - matchDistance);
      int end = min(i + matchDistance + 1, len2);

      for (int j = start; j < end; j++) {
        if (s2Matches[j] || s1[i] != s2[j]) continue;
        s1Matches[i] = true;
        s2Matches[j] = true;
        matches++;
        break;
      }
    }

    if (matches == 0) return 0.0;

    // Count transpositions
    int k = 0;
    for (int i = 0; i < len1; i++) {
      if (!s1Matches[i]) continue;
      while (!s2Matches[k]) k++;
      if (s1[i] != s2[k]) transpositions++;
      k++;
    }

    return ((matches / len1) + 
            (matches / len2) + 
            ((matches - transpositions / 2) / matches)) / 3.0;
  }

  /// Calculate character-level Cosine Similarity
  /// Returns a score between 0 and 1
  static double cosineSimilarity(String s1, String s2) {
    s1 = s1.toLowerCase();
    s2 = s2.toLowerCase();
    
    if (s1 == s2) return 1.0;
    if (s1.isEmpty || s2.isEmpty) return 0.0;

    // Create character frequency maps
    Map<String, int> freq1 = _characterFrequency(s1);
    Map<String, int> freq2 = _characterFrequency(s2);

    // Get all unique characters
    Set<String> allChars = {...freq1.keys, ...freq2.keys};

    // Calculate dot product and magnitudes
    double dotProduct = 0;
    double magnitude1 = 0;
    double magnitude2 = 0;

    for (String char in allChars) {
      int count1 = freq1[char] ?? 0;
      int count2 = freq2[char] ?? 0;
      
      dotProduct += count1 * count2;
      magnitude1 += count1 * count1;
      magnitude2 += count2 * count2;
    }

    if (magnitude1 == 0 || magnitude2 == 0) return 0.0;

    return dotProduct / (sqrt(magnitude1) * sqrt(magnitude2));
  }

  /// Helper method to calculate character frequency
  static Map<String, int> _characterFrequency(String s) {
    Map<String, int> freq = {};
    for (int i = 0; i < s.length; i++) {
      String char = s[i];
      freq[char] = (freq[char] ?? 0) + 1;
    }
    return freq;
  }

  /// Calculate the absolute difference in length between two strings
  static int lengthDifference(String s1, String s2) {
    return (s1.length - s2.length).abs();
  }

  /// Count the number of common characters between two strings
  static int commonCharacters(String s1, String s2) {
    s1 = s1.toLowerCase();
    s2 = s2.toLowerCase();
    
    Map<String, int> freq1 = _characterFrequency(s1);
    Map<String, int> freq2 = _characterFrequency(s2);

    int common = 0;
    for (String char in freq1.keys) {
      if (freq2.containsKey(char)) {
        common += min(freq1[char]!, freq2[char]!);
      }
    }

    return common;
  }

  /// Simple phonetic matching using Soundex algorithm
  /// Returns true if both strings have the same Soundex code
  static bool phoneticMatch(String s1, String s2) {
    return _soundex(s1) == _soundex(s2);
  }

  /// Soundex algorithm implementation
  /// Converts a string to its Soundex code (e.g., "Robert" -> "R163")
  static String _soundex(String s) {
    if (s.isEmpty) return "";
    
    s = s.toUpperCase();
    
    // Soundex character mappings
    Map<String, String> soundexMap = {
      'B': '1', 'F': '1', 'P': '1', 'V': '1',
      'C': '2', 'G': '2', 'J': '2', 'K': '2', 'Q': '2', 'S': '2', 'X': '2', 'Z': '2',
      'D': '3', 'T': '3',
      'L': '4',
      'M': '5', 'N': '5',
      'R': '6'
    };

    String code = s[0];
    String prevCode = soundexMap[s[0]] ?? '';

    for (int i = 1; i < s.length && code.length < 4; i++) {
      String currentCode = soundexMap[s[i]] ?? '';
      
      if (currentCode.isNotEmpty && currentCode != prevCode) {
        code += currentCode;
        prevCode = currentCode;
      } else if (currentCode.isEmpty) {
        prevCode = '';
      }
    }

    // Pad with zeros if necessary
    while (code.length < 4) {
      code += '0';
    }

    return code;
  }

  /// Calculate all similarity metrics at once
  /// Returns a map with all similarity scores
  static Map<String, dynamic> calculateAllMetrics(String guess, String correct) {
    int levDistance = levenshteinDistance(guess, correct);
    
    return {
      'levenshtein_distance': levDistance,
      'normalized_levenshtein': normalizedLevenshtein(guess, correct),
      'jaro_winkler_score': jaroWinklerSimilarity(guess, correct),
      'cosine_similarity': cosineSimilarity(guess, correct),
      'phonetic_match': phoneticMatch(guess, correct),
      'length_difference': lengthDifference(guess, correct),
      'common_characters': commonCharacters(guess, correct),
    };
  }

  /// Get a simple similarity score (0-100) for user feedback
  /// Uses a weighted combination of metrics
  static int getSimpleScore(String guess, String correct) {
    if (guess.toLowerCase() == correct.toLowerCase()) return 100;
    
    double normLev = normalizedLevenshtein(guess, correct);
    double jw = jaroWinklerSimilarity(guess, correct);
    double cosine = cosineSimilarity(guess, correct);
    
    // Weighted average (you can adjust weights based on your needs)
    double score = (normLev * 0.4) + (jw * 0.4) + (cosine * 0.2);
    
    return (score * 100).round();
  }

  /// Get a text description of how close the guess was
  static String getSimilarityDescription(int score) {
    if (score == 100) return "Perfect match!";
    if (score >= 90) return "Very close!";
    if (score >= 75) return "Close";
    if (score >= 60) return "Somewhat similar";
    if (score >= 40) return "Moderately different";
    return "Quite different";
  }
}

// ========================================
// EXAMPLE USAGE
// ========================================

void main() {
  // Example: Comparing user guess with correct answer
  String correctWord = "listen";
  String userGuess = "silent";
  
  print("Correct word: $correctWord");
  print("User guess: $userGuess");
  print("");
  
  var metrics = SimilarityCalculator.calculateAllMetrics(userGuess, correctWord);
  
  print("Similarity Metrics:");
  print("- Levenshtein Distance: ${metrics['levenshtein_distance']}");
  print("- Normalized Levenshtein: ${(metrics['normalized_levenshtein'] * 100).toStringAsFixed(1)}%");
  print("- Jaro-Winkler Score: ${(metrics['jaro_winkler_score'] * 100).toStringAsFixed(1)}%");
  print("- Cosine Similarity: ${(metrics['cosine_similarity'] * 100).toStringAsFixed(1)}%");
  print("- Phonetic Match: ${metrics['phonetic_match']}");
  print("- Length Difference: ${metrics['length_difference']}");
  print("- Common Characters: ${metrics['common_characters']}");
  print("");
  
  int simpleScore = SimilarityCalculator.getSimpleScore(userGuess, correctWord);
  String description = SimilarityCalculator.getSimilarityDescription(simpleScore);
  
  print("Simple Score: $simpleScore/100 - $description");
}
