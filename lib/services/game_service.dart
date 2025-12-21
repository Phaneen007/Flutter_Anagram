import 'package:flutter/material.dart';
import 'database_helper.dart';
import '../models/models.dart';
import '../utils/similarity_calculator.dart';
import 'dart:async';
import 'dart:io' show Platform;
import 'package:package_info_plus/package_info_plus.dart';
import '../utils/platform_helper.dart';

/// Game Service
///
/// This service orchestrates the game logic and database operations.
/// It handles game flow, timing, scoring, and data persistence.
class GameService {
  final DatabaseHelper _db = DatabaseHelper.instance;

  // Current game state
  int? currentUserId;
  int? currentSessionId;
  List<Anagram> currentAnagrams = [];
  Map<int, DateTime> anagramStartTimes = {};
  Timer? gameTimer;
  int remainingSeconds = 90;

  // ========================================
  // INITIALIZATION
  // ========================================

  /// Initialize the database
  Future<void> initialize() async {
    try {
      await _db.initialize();
      print('GameService: Database initialized successfully');
    } catch (e) {
      print('GameService: Error initializing database: $e');
      rethrow;
    }
  }

  // ========================================
  // USER MANAGEMENT
  // ========================================

  /// Register a new user with demographic information
  Future<int> registerUser({
    required String username,
    String? email,
    required String profession,
    required int yearsOfExperience,
    required String ageRange,
    required String educationLevel,
    required String nativeLanguage,
    String? gender,
  }) async {
    final user = User(
      username: username,
      email: email,
      profession: profession,
      yearsOfExperience: yearsOfExperience,
      ageRange: ageRange,
      educationLevel: educationLevel,
      nativeLanguage: nativeLanguage,
      gender: gender,
      createdAt: DateTime.now(),
      lastActive: DateTime.now(),
    );

    int userId = await _db.createUser(user.toMap());
    currentUserId = userId;
    return userId;
  }

  /// Save user questionnaire responses
  Future<void> saveQuestionnaire({
    required int userId,
    required String cognitiveGamesFrequency,
    required String wordGameExperience,
    required String primaryLanguageProficiency,
    required double dailyReadingHours,
    required bool puzzleSolvingHobby,
    String? educationField,
    required bool technicalBackground,
    required bool playsCrosswords,
    required bool playsScrabble,
    required bool playsWordle,
  }) async {
    final questionnaire = UserQuestionnaire(
      userId: userId,
      cognitiveGamesFrequency: cognitiveGamesFrequency,
      wordGameExperience: wordGameExperience,
      primaryLanguageProficiency: primaryLanguageProficiency,
      dailyReadingHours: dailyReadingHours,
      puzzleSolvingHobby: puzzleSolvingHobby,
      educationField: educationField,
      technicalBackground: technicalBackground,
      playsCrosswords: playsCrosswords,
      playsScrabble: playsScrabble,
      playsWordle: playsWordle,
      responseTimestamp: DateTime.now(),
    );

    await _db.saveQuestionnaire(questionnaire.toMap());
  }

  /// Login user (retrieve user by username)
  Future<User?> loginUser(String username) async {
    final userMap = await _db.getUserByUsername(username);
    if (userMap != null) {
      currentUserId = userMap['user_id'] as int?;
      return User.fromMap(userMap);
    }
    return null;
  }

  // ========================================
  // GAME SESSION MANAGEMENT
  // ========================================

  /// Start a new game session
  Future<int> startGameSession({
    required int userId,
    required String questionText,
    required String topicAnswer,
    required List<String> relatedWords,
    required List<String> randomWords,
    String? llmModel,
  }) async {
    // Get device info
    String deviceType = getDeviceType();

    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    String appVersion = packageInfo.version;

    // Create session
    final session = GameSession(
      userId: userId,
      questionText: questionText,
      topicAnswer: topicAnswer,
      sessionStartTime: DateTime.now(),
      llmModelUsed: llmModel,
      deviceType: deviceType,
      appVersion: appVersion,
    );

    currentSessionId = await _db.createGameSession(session.toMap());

    // Log session start event
    await _db.logEvent(
      sessionId: currentSessionId!,
      eventType: EventType.sessionStart.value,
    );

    // Create anagram records
    await _createAnagramRecords(
      sessionId: currentSessionId!,
      relatedWords: relatedWords,
      randomWords: randomWords,
    );

    // Start timer
    remainingSeconds = 90;
    _startTimer();

    return currentSessionId!;
  }

  /// Create anagram records for the session
  Future<void> _createAnagramRecords({
    required int sessionId,
    required List<String> relatedWords,
    required List<String> randomWords,
  }) async {
    currentAnagrams.clear();
    anagramStartTimes.clear();

    List<Map<String, dynamic>> allWords = [];

    // Add related words
    for (var word in relatedWords) {
      allWords.add({
        'word': word,
        'is_related': true,
      });
    }

    // Add random words
    for (var word in randomWords) {
      allWords.add({
        'word': word,
        'is_related': false,
      });
    }

    // Shuffle to randomize order
    allWords.shuffle();

    // Create anagram records
    for (int i = 0; i < allWords.length; i++) {
      String originalWord = allWords[i]['word'] as String;
      bool isRelated = allWords[i]['is_related'] as bool;
      String anagramWord = _makeAnagram(originalWord);

      final anagram = Anagram(
        sessionId: sessionId,
        anagramPosition: i + 1,
        originalWord: originalWord,
        anagramWord: anagramWord,
        isRelatedWord: isRelated,
        timeStarted: DateTime.now(),
      );

      int anagramId = await _db.createAnagram(anagram.toMap());

      // Create a new Anagram object with the ID for our list
      final anagramWithId = Anagram(
        anagramId: anagramId,
        sessionId: sessionId,
        anagramPosition: i + 1,
        originalWord: originalWord,
        anagramWord: anagramWord,
        isRelatedWord: isRelated,
        timeStarted: DateTime.now(),
      );

      currentAnagrams.add(anagramWithId);
      anagramStartTimes[anagramId] = DateTime.now();

      // Log anagram shown event
      await _db.logEvent(
        sessionId: sessionId,
        anagramId: anagramId,
        eventType: EventType.anagramShown.value,
      );
    }
  }

  /// Create an anagram from a word (shuffle letters)
  String _makeAnagram(String word) {
    List<String> letters = word.split('');
    for (int i = 0; i < 10; i++) {
      letters.shuffle();
      String shuffled = letters.join('');
      if (shuffled != word) return shuffled;
    }
    return letters.join('');
  }

  /// Start the countdown timer
  void _startTimer() {
    gameTimer?.cancel();
    gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds > 0) {
        remainingSeconds--;
      } else {
        timer.cancel();
        _handleTimeUp();
      }
    });
  }

  /// Handle time up scenario
  Future<void> _handleTimeUp() async {
    if (currentSessionId != null) {
      await completeSession();
    }
  }

  // ========================================
  // GUESS SUBMISSION
  // ========================================

  /// Submit a guess for an anagram
  Future<Map<String, dynamic>> submitGuess({
    required int anagramId,
    required String originalWord,
    required String userGuess,
    required bool hintUsed,
  }) async {
    // Check if correct
    bool isCorrect = userGuess.toLowerCase().trim() == originalWord.toLowerCase().trim();

    // Calculate points
    double points = 0.0;
    if (isCorrect) {
      points = hintUsed ? 0.5 : 1.0;
    }

    // Calculate time taken
    DateTime startTime = anagramStartTimes[anagramId] ?? DateTime.now();
    int timeToSolve = DateTime.now().difference(startTime).inSeconds;

    // Update anagram record
    await _db.updateAnagramGuess(
      anagramId: anagramId,
      userGuess: userGuess,
      isCorrect: isCorrect,
      pointsAwarded: points,
      timeToSolveSeconds: timeToSolve,
    );

    // Calculate and save similarity scores- commenting out to do it later instead of dynamically
    /*
    var metrics = SimilarityCalculator.calculateAllMetrics(userGuess, originalWord);

    final similarityScores = SimilarityScores(
      anagramId: anagramId,
      levenshteinDistance: metrics['levenshtein_distance'] as int?,
      normalizedLevenshtein: metrics['normalized_levenshtein'] as double?,
      jaroWinklerScore: metrics['jaro_winkler_score'] as double?,
      cosineSimilarity: metrics['cosine_similarity'] as double?,
      phoneticMatch: metrics['phonetic_match'] as bool,
      lengthDifference: metrics['length_difference'] as int?,
      commonCharacters: metrics['common_characters'] as int?,
      calculatedAt: DateTime.now(),
    );

    await _db.saveSimilarityScores(similarityScores.toMap());
*/
    // Log guess submitted event
    await _db.logEvent(
      sessionId: currentSessionId!,
      anagramId: anagramId,
      eventType: EventType.guessSubmitted.value,
      additionalData: '{"correct": $isCorrect, "points": $points}',
    );

    return {
      'is_correct': isCorrect,
      'points': points,
      'time_to_solve': timeToSolve,
      'similarity_score': SimilarityCalculator.getSimpleScore(userGuess, originalWord),
    };
  }

  /// Mark hint as used for an anagram
  Future<void> useHint(int anagramId) async {
    await _db.markHintUsed(anagramId);

    // Log hint requested event
    await _db.logEvent(
      sessionId: currentSessionId!,
      anagramId: anagramId,
      eventType: EventType.hintRequested.value,
    );
  }

  // ========================================
  // SESSION COMPLETION
  // ========================================

  /// Complete the current game session
  Future<Map<String, dynamic>> completeSession() async {
    if (currentSessionId == null) {
      throw Exception("No active session");
    }

    gameTimer?.cancel();

    // Calculate total time
    var session = await _db.getGameSession(currentSessionId!);
    if (session != null) {
      DateTime startTime = DateTime.parse(session['session_start_time'] as String);
      int totalTime = DateTime.now().difference(startTime).inSeconds;

      // Complete the session
      await _db.completeGameSession(currentSessionId!, totalTime);

      // Get final scores
      var anagrams = await _db.getSessionAnagrams(currentSessionId!);
      double totalScore = 0;
      int hintsUsed = 0;

      for (var anagram in anagrams) {
        totalScore += ((anagram['points_awarded'] as num?)?.toDouble() ?? 0.0);
        if ((anagram['hint_used'] as int?) == 1) hintsUsed++;
      }

      // Log session completed event
      await _db.logEvent(
        sessionId: currentSessionId!,
        eventType: EventType.sessionCompleted.value,
        additionalData: '{"total_score": $totalScore, "total_time": $totalTime}',
      );

      return {
        'total_score': totalScore,
        'total_time': totalTime,
        'hints_used': hintsUsed,
        'anagrams_count': anagrams.length,
      };
    }

    return {};
  }

  // ========================================
  // ANALYTICS & REPORTING
  // ========================================

  /// Get user performance statistics
  Future<Map<String, dynamic>?> getUserPerformance(int userId) async {
    return await _db.getUserPerformance(userId);
  }

  /// Get user session history
  Future<List<GameSession>> getUserSessionHistory(int userId) async {
    var sessions = await _db.getUserSessions(userId);
    return sessions.map((s) => GameSession.fromMap(s)).toList();
  }

  /// Export all user data for research
  Future<Map<String, dynamic>> exportUserData(int userId) async {
    return _db.exportUserData(userId);
  }

  // ========================================
  // UTILITY METHODS
  // ========================================

  /// Get remaining time in seconds
  int getRemainingTime() {
    return remainingSeconds;
  }

  /// Pause the game
  Future<void> pauseGame() async {
    gameTimer?.cancel();
    if (currentSessionId != null) {
      await _db.logEvent(
        sessionId: currentSessionId!,
        eventType: EventType.sessionPaused.value,
      );
    }
  }

  /// Resume the game
  Future<void> resumeGame() async {
    _startTimer();
    if (currentSessionId != null) {
      await _db.logEvent(
        sessionId: currentSessionId!,
        eventType: EventType.sessionResumed.value,
      );
    }
  }

  /// Dispose resources
  void dispose() {
    gameTimer?.cancel();
  }
}

// ========================================
// EXAMPLE WIDGET USAGE
// ========================================

class GameScreen extends StatefulWidget {
  final int userId;

  const GameScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final GameService _gameService = GameService();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  Future<void> _initializeGame() async {
    // Example: Start a game session
    await _gameService.startGameSession(
      userId: widget.userId,
      questionText: "What is your favorite hobby?",
      topicAnswer: "reading",
      relatedWords: ["book", "novel", "library"],
      randomWords: ["apple", "computer"],
      llmModel: "google/gemini-pro-1.5",
    );

    setState(() {
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _gameService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Anagram Challenge'),
        actions: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: Text(
                'Time: ${_gameService.getRemainingTime()}s',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: const Center(
        child: Text('Game UI goes here'),
      ),
    );
  }
}