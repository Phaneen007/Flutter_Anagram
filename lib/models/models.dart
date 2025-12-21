/// Data Models for Anagram Game Study
///
/// These models represent the database entities and provide
/// easy serialization/deserialization for the Flutter app.

import 'dart:convert';

// ========================================
// USER MODEL
// ========================================

class User {
  final int? userId;
  final String username;
  final String? email;
  final String? profession;
  final int? yearsOfExperience;
  final String? ageRange;
  final String? educationLevel;
  final String? nativeLanguage;
  final String? gender;
  final DateTime? createdAt;
  final DateTime? lastActive;

  User({
    this.userId,
    required this.username,
    this.email,
    this.profession,
    this.yearsOfExperience,
    this.ageRange,
    this.educationLevel,
    this.nativeLanguage,
    this.gender,
    this.createdAt,
    this.lastActive,
  });

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'username': username,
      'email': email,
      'profession': profession,
      'years_of_experience': yearsOfExperience,
      'age_range': ageRange,
      'education_level': educationLevel,
      'native_language': nativeLanguage,
      'gender': gender,
      'created_at': createdAt?.toIso8601String(),
      'last_active': lastActive?.toIso8601String(),
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      userId: map['user_id'] as int?,
      username: map['username'] as String,
      email: map['email'] as String?,
      profession: map['profession'] as String?,
      yearsOfExperience: map['years_of_experience'] as int?,
      ageRange: map['age_range'] as String?,
      educationLevel: map['education_level'] as String?,
      nativeLanguage: map['native_language'] as String?,
      gender: map['gender'] as String?,
      createdAt: map['created_at'] != null ? DateTime.parse(map['created_at'] as String) : null,
      lastActive: map['last_active'] != null ? DateTime.parse(map['last_active'] as String) : null,
    );
  }

  String toJson() => json.encode(toMap());
  factory User.fromJson(String source) => User.fromMap(json.decode(source) as Map<String, dynamic>);
}

// ========================================
// GAME SESSION MODEL
// ========================================

class GameSession {
  final int? sessionId;
  final int userId;
  final String questionText;
  final String topicAnswer;
  final double? totalScore;
  final int? totalTimeSeconds;
  final DateTime? sessionStartTime;
  final DateTime? sessionEndTime;
  final bool sessionCompleted;
  final int numHintsUsed;
  final String? llmModelUsed;
  final String? deviceType;
  final String? appVersion;

  GameSession({
    this.sessionId,
    required this.userId,
    required this.questionText,
    required this.topicAnswer,
    this.totalScore,
    this.totalTimeSeconds,
    this.sessionStartTime,
    this.sessionEndTime,
    this.sessionCompleted = false,
    this.numHintsUsed = 0,
    this.llmModelUsed,
    this.deviceType,
    this.appVersion,
  });

  Map<String, dynamic> toMap() {
    return {
      'session_id': sessionId,
      'user_id': userId,
      'question_text': questionText,
      'topic_answer': topicAnswer,
      'total_score': totalScore,
      'total_time_seconds': totalTimeSeconds,
      'session_start_time': sessionStartTime?.toIso8601String(),
      'session_end_time': sessionEndTime?.toIso8601String(),
      'session_completed': sessionCompleted ? 1 : 0,
      'num_hints_used': numHintsUsed,
      'llm_model_used': llmModelUsed,
      'device_type': deviceType,
      'app_version': appVersion,
    };
  }

  factory GameSession.fromMap(Map<String, dynamic> map) {
    return GameSession(
      sessionId: map['session_id'] as int?,
      userId: map['user_id'] as int,
      questionText: map['question_text'] as String,
      topicAnswer: map['topic_answer'] as String,
      totalScore: map['total_score'] != null ? (map['total_score'] as num).toDouble() : null,
      totalTimeSeconds: map['total_time_seconds'] as int?,
      sessionStartTime: map['session_start_time'] != null
          ? DateTime.parse(map['session_start_time'] as String)
          : null,
      sessionEndTime: map['session_end_time'] != null
          ? DateTime.parse(map['session_end_time'] as String)
          : null,
      sessionCompleted: (map['session_completed'] as int?) == 1,
      numHintsUsed: (map['num_hints_used'] as int?) ?? 0,
      llmModelUsed: map['llm_model_used'] as String?,
      deviceType: map['device_type'] as String?,
      appVersion: map['app_version'] as String?,
    );
  }

  String toJson() => json.encode(toMap());
  factory GameSession.fromJson(String source) => GameSession.fromMap(json.decode(source) as Map<String, dynamic>);
}

// ========================================
// ANAGRAM MODEL
// ========================================

class Anagram {
  final int? anagramId;
  final int sessionId;
  final int anagramPosition;
  final String originalWord;
  final String anagramWord;
  final bool isRelatedWord;
  final String? userGuess;
  final bool isCorrect;
  final bool hintUsed;
  final double pointsAwarded;
  final int? timeToSolveSeconds;
  final DateTime? timeStarted;
  final DateTime? guessTimestamp;

  Anagram({
    this.anagramId,
    required this.sessionId,
    required this.anagramPosition,
    required this.originalWord,
    required this.anagramWord,
    required this.isRelatedWord,
    this.userGuess,
    this.isCorrect = false,
    this.hintUsed = false,
    this.pointsAwarded = 0.0,
    this.timeToSolveSeconds,
    this.timeStarted,
    this.guessTimestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'anagram_id': anagramId,
      'session_id': sessionId,
      'anagram_position': anagramPosition,
      'original_word': originalWord,
      'anagram_word': anagramWord,
      'is_related_word': isRelatedWord ? 1 : 0,
      'user_guess': userGuess,
      'is_correct': isCorrect ? 1 : 0,
      'hint_used': hintUsed ? 1 : 0,
      'points_awarded': pointsAwarded,
      'time_to_solve_seconds': timeToSolveSeconds,
      'time_started': timeStarted?.toIso8601String(),
      'guess_timestamp': guessTimestamp?.toIso8601String(),
    };
  }

  factory Anagram.fromMap(Map<String, dynamic> map) {
    return Anagram(
      anagramId: map['anagram_id'] as int?,
      sessionId: map['session_id'] as int,
      anagramPosition: map['anagram_position'] as int,
      originalWord: map['original_word'] as String,
      anagramWord: map['anagram_word'] as String,
      isRelatedWord: (map['is_related_word'] as int?) == 1,
      userGuess: map['user_guess'] as String?,
      isCorrect: (map['is_correct'] as int?) == 1,
      hintUsed: (map['hint_used'] as int?) == 1,
      pointsAwarded: map['points_awarded'] != null ? (map['points_awarded'] as num).toDouble() : 0.0,
      timeToSolveSeconds: map['time_to_solve_seconds'] as int?,
      timeStarted: map['time_started'] != null
          ? DateTime.parse(map['time_started'] as String)
          : null,
      guessTimestamp: map['guess_timestamp'] != null
          ? DateTime.parse(map['guess_timestamp'] as String)
          : null,
    );
  }

  String toJson() => json.encode(toMap());
  factory Anagram.fromJson(String source) => Anagram.fromMap(json.decode(source) as Map<String, dynamic>);
}

// ========================================
// SIMILARITY SCORES MODEL
// ========================================

class SimilarityScores {
  final int? similarityId;
  final int anagramId;
  final int? levenshteinDistance;
  final double? normalizedLevenshtein;
  final double? jaroWinklerScore;
  final double? cosineSimilarity;
  final bool phoneticMatch;
  final int? lengthDifference;
  final int? commonCharacters;
  final DateTime? calculatedAt;

  SimilarityScores({
    this.similarityId,
    required this.anagramId,
    this.levenshteinDistance,
    this.normalizedLevenshtein,
    this.jaroWinklerScore,
    this.cosineSimilarity,
    this.phoneticMatch = false,
    this.lengthDifference,
    this.commonCharacters,
    this.calculatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'similarity_id': similarityId,
      'anagram_id': anagramId,
      'levenshtein_distance': levenshteinDistance,
      'normalized_levenshtein': normalizedLevenshtein,
      'jaro_winkler_score': jaroWinklerScore,
      'cosine_similarity': cosineSimilarity,
      'phonetic_match': phoneticMatch ? 1 : 0,
      'length_difference': lengthDifference,
      'common_characters': commonCharacters,
      'calculated_at': calculatedAt?.toIso8601String(),
    };
  }

  factory SimilarityScores.fromMap(Map<String, dynamic> map) {
    return SimilarityScores(
      similarityId: map['similarity_id'] as int?,
      anagramId: map['anagram_id'] as int,
      levenshteinDistance: map['levenshtein_distance'] as int?,
      normalizedLevenshtein: map['normalized_levenshtein'] != null
          ? (map['normalized_levenshtein'] as num).toDouble()
          : null,
      jaroWinklerScore: map['jaro_winkler_score'] != null
          ? (map['jaro_winkler_score'] as num).toDouble()
          : null,
      cosineSimilarity: map['cosine_similarity'] != null
          ? (map['cosine_similarity'] as num).toDouble()
          : null,
      phoneticMatch: (map['phonetic_match'] as int?) == 1,
      lengthDifference: map['length_difference'] as int?,
      commonCharacters: map['common_characters'] as int?,
      calculatedAt: map['calculated_at'] != null
          ? DateTime.parse(map['calculated_at'] as String)
          : null,
    );
  }

  String toJson() => json.encode(toMap());
  factory SimilarityScores.fromJson(String source) =>
      SimilarityScores.fromMap(json.decode(source) as Map<String, dynamic>);
}

// ========================================
// USER QUESTIONNAIRE MODEL
// ========================================

class UserQuestionnaire {
  final int? questionnaireId;
  final int userId;
  final String? cognitiveGamesFrequency;
  final String? wordGameExperience;
  final String? primaryLanguageProficiency;
  final double? dailyReadingHours;
  final bool puzzleSolvingHobby;
  final String? educationField;
  final bool technicalBackground;
  final bool playsCrosswords;
  final bool playsScrabble;
  final bool playsWordle;
  final DateTime? responseTimestamp;

  UserQuestionnaire({
    this.questionnaireId,
    required this.userId,
    this.cognitiveGamesFrequency,
    this.wordGameExperience,
    this.primaryLanguageProficiency,
    this.dailyReadingHours,
    this.puzzleSolvingHobby = false,
    this.educationField,
    this.technicalBackground = false,
    this.playsCrosswords = false,
    this.playsScrabble = false,
    this.playsWordle = false,
    this.responseTimestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'questionnaire_id': questionnaireId,
      'user_id': userId,
      'cognitive_games_frequency': cognitiveGamesFrequency,
      'word_game_experience': wordGameExperience,
      'primary_language_proficiency': primaryLanguageProficiency,
      'daily_reading_hours': dailyReadingHours,
      'puzzle_solving_hobby': puzzleSolvingHobby ? 1 : 0,
      'education_field': educationField,
      'technical_background': technicalBackground ? 1 : 0,
      'plays_crosswords': playsCrosswords ? 1 : 0,
      'plays_scrabble': playsScrabble ? 1 : 0,
      'plays_wordle': playsWordle ? 1 : 0,
      'response_timestamp': responseTimestamp?.toIso8601String(),
    };
  }

  factory UserQuestionnaire.fromMap(Map<String, dynamic> map) {
    return UserQuestionnaire(
      questionnaireId: map['questionnaire_id'] as int?,
      userId: map['user_id'] as int,
      cognitiveGamesFrequency: map['cognitive_games_frequency'] as String?,
      wordGameExperience: map['word_game_experience'] as String?,
      primaryLanguageProficiency: map['primary_language_proficiency'] as String?,
      dailyReadingHours: map['daily_reading_hours'] != null
          ? (map['daily_reading_hours'] as num).toDouble()
          : null,
      puzzleSolvingHobby: (map['puzzle_solving_hobby'] as int?) == 1,
      educationField: map['education_field'] as String?,
      technicalBackground: (map['technical_background'] as int?) == 1,
      playsCrosswords: (map['plays_crosswords'] as int?) == 1,
      playsScrabble: (map['plays_scrabble'] as int?) == 1,
      playsWordle: (map['plays_wordle'] as int?) == 1,
      responseTimestamp: map['response_timestamp'] != null
          ? DateTime.parse(map['response_timestamp'] as String)
          : null,
    );
  }

  String toJson() => json.encode(toMap());
  factory UserQuestionnaire.fromJson(String source) =>
      UserQuestionnaire.fromMap(json.decode(source) as Map<String, dynamic>);
}

// ========================================
// SESSION EVENT MODEL
// ========================================

class SessionEvent {
  final int? eventId;
  final int sessionId;
  final int? anagramId;
  final String eventType;
  final DateTime? eventTimestamp;
  final String? additionalData;

  SessionEvent({
    this.eventId,
    required this.sessionId,
    this.anagramId,
    required this.eventType,
    this.eventTimestamp,
    this.additionalData,
  });

  Map<String, dynamic> toMap() {
    return {
      'event_id': eventId,
      'session_id': sessionId,
      'anagram_id': anagramId,
      'event_type': eventType,
      'event_timestamp': eventTimestamp?.toIso8601String(),
      'additional_data': additionalData,
    };
  }

  factory SessionEvent.fromMap(Map<String, dynamic> map) {
    return SessionEvent(
      eventId: map['event_id'] as int?,
      sessionId: map['session_id'] as int,
      anagramId: map['anagram_id'] as int?,
      eventType: map['event_type'] as String,
      eventTimestamp: map['event_timestamp'] != null
          ? DateTime.parse(map['event_timestamp'] as String)
          : null,
      additionalData: map['additional_data'] as String?,
    );
  }

  String toJson() => json.encode(toMap());
  factory SessionEvent.fromJson(String source) =>
      SessionEvent.fromMap(json.decode(source) as Map<String, dynamic>);
}

// ========================================
// ENUMS FOR VALIDATION
// ========================================

enum AgeRange {
  range18_25('18-25'),
  range26_35('26-35'),
  range36_45('36-45'),
  range46_55('46-55'),
  range56Plus('56+'),
  preferNotToSay('Prefer not to say');

  final String value;
  const AgeRange(this.value);
}

enum EducationLevel {
  highSchool('High School'),
  bachelors('Bachelor\'s'),
  masters('Master\'s'),
  phd('PhD'),
  other('Other');

  final String value;
  const EducationLevel(this.value);
}

enum Frequency {
  never('Never'),
  rarely('Rarely'),
  sometimes('Sometimes'),
  often('Often'),
  daily('Daily');

  final String value;
  const Frequency(this.value);
}

enum ExperienceLevel {
  none('None'),
  beginner('Beginner'),
  intermediate('Intermediate'),
  advanced('Advanced'),
  expert('Expert');

  final String value;
  const ExperienceLevel(this.value);
}

enum LanguageProficiency {
  native('Native'),
  fluent('Fluent'),
  intermediate('Intermediate'),
  basic('Basic');

  final String value;
  const LanguageProficiency(this.value);
}

enum EventType {
  sessionStart('session_start'),
  anagramShown('anagram_shown'),
  guessAttempted('guess_attempted'),
  guessSubmitted('guess_submitted'),
  hintRequested('hint_requested'),
  hintShown('hint_shown'),
  sessionPaused('session_paused'),
  sessionResumed('session_resumed'),
  sessionCompleted('session_completed'),
  sessionAbandoned('session_abandoned');

  final String value;
  const EventType(this.value);
}