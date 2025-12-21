import 'dart:async';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/models.dart';

/// Database Helper Class for Anagram Game Study (Web-Compatible)
///
/// This singleton class manages all database operations using Hive.
/// Hive works on all platforms including web, mobile, and desktop.
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  // Box names
  static const String _usersBox = 'users';
  static const String _sessionsBox = 'game_sessions';
  static const String _anagramsBox = 'anagrams';
  static const String _similarityBox = 'similarity_scores';
  static const String _questionnaireBox = 'user_questionnaire';
  static const String _eventsBox = 'session_events';

  bool _initialized = false;

  DatabaseHelper._init();

  /// Initialize Hive database
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      print('Initializing Hive database...');
      await Hive.initFlutter();

      // Open all boxes
      await Hive.openBox<Map>(_usersBox);
      await Hive.openBox<Map>(_sessionsBox);
      await Hive.openBox<Map>(_anagramsBox);
      await Hive.openBox<Map>(_similarityBox);
      await Hive.openBox<Map>(_questionnaireBox);
      await Hive.openBox<Map>(_eventsBox);

      _initialized = true;
      print('Hive database initialized successfully');
    } catch (e) {
      print('Error initializing Hive: $e');
      rethrow;
    }
  }

  /// Get a box by name
  Box<Map> _getBox(String boxName) {
    if (!Hive.isBoxOpen(boxName)) {
      throw Exception('Box $boxName is not open. Call initialize() first.');
    }
    return Hive.box<Map>(boxName);
  }

  // ========================================
  // USER OPERATIONS
  // ========================================

  /// Create a new user
  Future<int> createUser(Map<String, dynamic> user) async {
    final Box<Map> box = _getBox(_usersBox);

    // Check for duplicate username
    final String? username = user['username'] as String?;
    if (username != null) {
      for (var key in box.keys) {
        final Map? existingUser = box.get(key);
        if (existingUser != null && existingUser['username'] == username) {
          throw Exception('Username already exists');
        }
      }
    }

    final int userId = box.length + 1;
    user['user_id'] = userId;
    await box.put(userId, user);
    return userId;
  }

  /// Get user by ID
  Future<Map<String, dynamic>?> getUser(int userId) async {
    final Box<Map> box = _getBox(_usersBox);
    final Map? user = box.get(userId);
    return user?.cast<String, dynamic>();
  }

  /// Get user by username
  Future<Map<String, dynamic>?> getUserByUsername(String username) async {
    final Box<Map> box = _getBox(_usersBox);

    for (var key in box.keys) {
      final Map? user = box.get(key);
      if (user != null && user['username'] == username) {
        return user.cast<String, dynamic>();
      }
    }
    return null;
  }

  /// Update user
  Future<int> updateUser(int userId, Map<String, dynamic> user) async {
    final Box<Map> box = _getBox(_usersBox);
    await box.put(userId, user);
    return 1;
  }

  // ========================================
  // GAME SESSION OPERATIONS
  // ========================================

  /// Create a new game session
  Future<int> createGameSession(Map<String, dynamic> session) async {
    final Box<Map> box = _getBox(_sessionsBox);
    final int sessionId = box.length + 1;
    session['session_id'] = sessionId;
    await box.put(sessionId, session);
    return sessionId;
  }

  /// Get session by ID
  Future<Map<String, dynamic>?> getGameSession(int sessionId) async {
    final Box<Map> box = _getBox(_sessionsBox);
    final Map? session = box.get(sessionId);
    return session?.cast<String, dynamic>();
  }

  /// Update game session
  Future<int> updateGameSession(int sessionId, Map<String, dynamic> session) async {
    final Box<Map> box = _getBox(_sessionsBox);
    await box.put(sessionId, session);
    return 1;
  }

  /// Complete a game session
  Future<int> completeGameSession(int sessionId, int totalTimeSeconds) async {
    final Box<Map> box = _getBox(_sessionsBox);
    final Map? session = box.get(sessionId);

    if (session != null) {
      session['session_completed'] = 1;
      session['session_end_time'] = DateTime.now().toIso8601String();
      session['total_time_seconds'] = totalTimeSeconds;
      await box.put(sessionId, session);
    }
    return 1;
  }

  /// Get all sessions for a user
  Future<List<Map<String, dynamic>>> getUserSessions(int userId) async {
    final Box<Map> box = _getBox(_sessionsBox);
    final List<Map<String, dynamic>> sessions = [];

    for (var key in box.keys) {
      final Map? session = box.get(key);
      if (session != null && session['user_id'] == userId) {
        sessions.add(session.cast<String, dynamic>());
      }
    }

    // Sort by start time (newest first)
    sessions.sort((a, b) {
      final String? timeA = a['session_start_time'] as String?;
      final String? timeB = b['session_start_time'] as String?;
      if (timeA == null || timeB == null) return 0;
      return timeB.compareTo(timeA);
    });

    return sessions;
  }

  // ========================================
  // ANAGRAM OPERATIONS
  // ========================================

  /// Create a new anagram record
  Future<int> createAnagram(Map<String, dynamic> anagram) async {
    final Box<Map> box = _getBox(_anagramsBox);
    final int anagramId = box.length + 1;
    anagram['anagram_id'] = anagramId;
    await box.put(anagramId, anagram);
    return anagramId;
  }

  /// Update anagram with user guess
  Future<int> updateAnagramGuess({
    required int anagramId,
    required String userGuess,
    required bool isCorrect,
    required double pointsAwarded,
    required int timeToSolveSeconds,
  }) async {
    final Box<Map> box = _getBox(_anagramsBox);
    final Map? anagram = box.get(anagramId);

    if (anagram != null) {
      anagram['user_guess'] = userGuess;
      anagram['is_correct'] = isCorrect ? 1 : 0;
      anagram['points_awarded'] = pointsAwarded;
      anagram['time_to_solve_seconds'] = timeToSolveSeconds;
      anagram['guess_timestamp'] = DateTime.now().toIso8601String();
      await box.put(anagramId, anagram);
    }
    return 1;
  }

  /// Mark hint as used for an anagram
  Future<int> markHintUsed(int anagramId) async {
    final Box<Map> box = _getBox(_anagramsBox);
    final Map? anagram = box.get(anagramId);

    if (anagram != null) {
      anagram['hint_used'] = 1;
      await box.put(anagramId, anagram);
    }
    return 1;
  }

  /// Get all anagrams for a session
  Future<List<Map<String, dynamic>>> getSessionAnagrams(int sessionId) async {
    final Box<Map> box = _getBox(_anagramsBox);
    final List<Map<String, dynamic>> anagrams = [];

    for (var key in box.keys) {
      final Map? anagram = box.get(key);
      if (anagram != null && anagram['session_id'] == sessionId) {
        anagrams.add(anagram.cast<String, dynamic>());
      }
    }

    // Sort by position
    anagrams.sort((a, b) {
      final int? posA = a['anagram_position'] as int?;
      final int? posB = b['anagram_position'] as int?;
      if (posA == null || posB == null) return 0;
      return posA.compareTo(posB);
    });

    return anagrams;
  }

  // ========================================
  // SIMILARITY SCORE OPERATIONS
  // ========================================

  /// Save similarity scores for an anagram
  Future<int> saveSimilarityScores(Map<String, dynamic> scores) async {
    final Box<Map> box = _getBox(_similarityBox);
    final int scoreId = box.length + 1;
    scores['similarity_id'] = scoreId;
    await box.put(scoreId, scores);
    return scoreId;
  }

  /// Get similarity scores for an anagram
  Future<Map<String, dynamic>?> getSimilarityScores(int anagramId) async {
    final Box<Map> box = _getBox(_similarityBox);

    for (var key in box.keys) {
      final Map? score = box.get(key);
      if (score != null && score['anagram_id'] == anagramId) {
        return score.cast<String, dynamic>();
      }
    }
    return null;
  }

  // ========================================
  // QUESTIONNAIRE OPERATIONS
  // ========================================

  /// Save user questionnaire
  Future<int> saveQuestionnaire(Map<String, dynamic> questionnaire) async {
    final Box<Map> box = _getBox(_questionnaireBox);
    final int userId = questionnaire['user_id'] as int;
    await box.put(userId, questionnaire);
    return userId;
  }

  /// Get user questionnaire
  Future<Map<String, dynamic>?> getQuestionnaire(int userId) async {
    final Box<Map> box = _getBox(_questionnaireBox);
    final Map? questionnaire = box.get(userId);
    return questionnaire?.cast<String, dynamic>();
  }

  // ========================================
  // EVENT TRACKING OPERATIONS
  // ========================================

  /// Log a session event
  Future<int> logEvent({
    required int sessionId,
    int? anagramId,
    required String eventType,
    String? additionalData,
  }) async {
    final Box<Map> box = _getBox(_eventsBox);
    final int eventId = box.length + 1;

    final Map<String, dynamic> event = {
      'event_id': eventId,
      'session_id': sessionId,
      'anagram_id': anagramId,
      'event_type': eventType,
      'additional_data': additionalData,
      'event_timestamp': DateTime.now().toIso8601String(),
    };

    await box.put(eventId, event);
    return eventId;
  }

  // ========================================
  // ANALYTICS & REPORTING QUERIES
  // ========================================

  /// Get user performance statistics
  Future<Map<String, dynamic>?> getUserPerformance(int userId) async {
    final List<Map<String, dynamic>> sessions = await getUserSessions(userId);

    if (sessions.isEmpty) return null;

    int totalSessions = sessions.length;
    double totalScore = 0;
    double totalTime = 0;
    double totalHints = 0;
    int completedSessions = 0;

    for (var session in sessions) {
      totalScore += (session['total_score'] as num?)?.toDouble() ?? 0;
      totalTime += (session['total_time_seconds'] as num?)?.toDouble() ?? 0;
      totalHints += (session['num_hints_used'] as num?)?.toDouble() ?? 0;
      if ((session['session_completed'] as int?) == 1) {
        completedSessions++;
      }
    }

    return {
      'total_sessions': totalSessions,
      'avg_score': totalSessions > 0 ? totalScore / totalSessions : 0,
      'avg_time': totalSessions > 0 ? totalTime / totalSessions : 0,
      'avg_hints': totalSessions > 0 ? totalHints / totalSessions : 0,
      'completed_sessions': completedSessions,
    };
  }

  /// Get anagram difficulty statistics
  Future<List<Map<String, dynamic>>> getAnagramDifficulty() async {
    final Box<Map> box = _getBox(_anagramsBox);
    final Map<String, Map<String, dynamic>> stats = {};

    for (var key in box.keys) {
      final Map? anagram = box.get(key);
      if (anagram != null) {
        final String word = anagram['original_word'] as String? ?? '';
        final String key = '$word-${anagram['is_related_word']}';

        if (!stats.containsKey(key)) {
          stats[key] = {
            'original_word': word,
            'is_related_word': anagram['is_related_word'],
            'times_presented': 0,
            'times_correct': 0,
            'total_time': 0.0,
            'hints_used': 0,
          };
        }

        stats[key]!['times_presented'] = (stats[key]!['times_presented'] as int) + 1;
        if ((anagram['is_correct'] as int?) == 1) {
          stats[key]!['times_correct'] = (stats[key]!['times_correct'] as int) + 1;
        }
        if (anagram['time_to_solve_seconds'] != null) {
          stats[key]!['total_time'] = (stats[key]!['total_time'] as double) +
              ((anagram['time_to_solve_seconds'] as num).toDouble());
        }
        if ((anagram['hint_used'] as int?) == 1) {
          stats[key]!['hints_used'] = (stats[key]!['hints_used'] as int) + 1;
        }
      }
    }

    return stats.values.toList();
  }

  /// Get hint usage impact
  Future<List<Map<String, dynamic>>> getHintUsageImpact() async {
    final Box<Map> box = _getBox(_anagramsBox);
    final Map<int, Map<String, dynamic>> stats = {
      0: {'hint_used': 0, 'total': 0, 'correct': 0, 'total_time': 0.0},
      1: {'hint_used': 1, 'total': 0, 'correct': 0, 'total_time': 0.0},
    };

    for (var key in box.keys) {
      final Map? anagram = box.get(key);
      if (anagram != null) {
        final int hintUsed = (anagram['hint_used'] as int?) ?? 0;
        stats[hintUsed]!['total'] = (stats[hintUsed]!['total'] as int) + 1;

        if ((anagram['is_correct'] as int?) == 1) {
          stats[hintUsed]!['correct'] = (stats[hintUsed]!['correct'] as int) + 1;
        }

        if (anagram['time_to_solve_seconds'] != null) {
          stats[hintUsed]!['total_time'] = (stats[hintUsed]!['total_time'] as double) +
              ((anagram['time_to_solve_seconds'] as num).toDouble());
        }
      }
    }

    return stats.values.toList();
  }

  // ========================================
  // DATA EXPORT
  // ========================================

  /// Export all data for a user (for research purposes)
  Future<Map<String, dynamic>> exportUserData(int userId) async {
    final Map<String, dynamic>? user = await getUser(userId);
    final Map<String, dynamic>? questionnaire = await getQuestionnaire(userId);
    final List<Map<String, dynamic>> sessions = await getUserSessions(userId);

    final List<Map<String, dynamic>> allAnagrams = [];
    for (var session in sessions) {
      final int? sessionId = session['session_id'] as int?;
      if (sessionId != null) {
        final List<Map<String, dynamic>> sessionAnagrams = await getSessionAnagrams(sessionId);
        allAnagrams.addAll(sessionAnagrams);
      }
    }

    return {
      'user': user,
      'questionnaire': questionnaire,
      'sessions': sessions,
      'anagrams': allAnagrams,
      'export_timestamp': DateTime.now().toIso8601String(),
    };
  }

  /// Get total user count
  Future<int> getTotalUsers() async {
    final Box<Map> box = _getBox(_usersBox);
    return box.length;
  }

  /// Get total sessions count
  Future<int> getTotalSessions() async {
    final Box<Map> box = _getBox(_sessionsBox);
    return box.length;
  }

  // ========================================
  // DATABASE MAINTENANCE
  // ========================================

  /// Close all boxes
  Future<void> close() async {
    await Hive.close();
    _initialized = false;
  }

  /// Delete all data (for testing)
  Future<void> deleteAllData() async {
    await Hive.deleteBoxFromDisk(_usersBox);
    await Hive.deleteBoxFromDisk(_sessionsBox);
    await Hive.deleteBoxFromDisk(_anagramsBox);
    await Hive.deleteBoxFromDisk(_similarityBox);
    await Hive.deleteBoxFromDisk(_questionnaireBox);
    await Hive.deleteBoxFromDisk(_eventsBox);
    _initialized = false;
  }
}