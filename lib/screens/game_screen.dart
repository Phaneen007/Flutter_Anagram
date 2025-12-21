import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../services/game_service.dart';
import '../services/llm_service.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int? _userId;
  bool _isLoading = true;
  bool _isGameStarted = false;

  // Game data
  String _selectedQuestion = '';
  String _topicAnswer = '';
  List<String> _originalWords = [];
  List<String> _anagrams = [];
  List<TextEditingController> _controllers = [];
  List<bool> _hintsUsed = [];
  List<String> _hints = [];
  List<bool> _submitted = []; // Track which anagrams are submitted
  List<int> _timePerAnagram = []; // Track time taken per anagram
  Map<int, DateTime> _anagramStartTimes = {}; // Start time for each anagram

  // Timer
  static const int totalSeconds = 90;
  int _remainingSeconds = totalSeconds;
  Timer? _timer;

  // Questions from your Python file
  final List<String> _questions = [
    "What is your favorite book?",
    "What is your favorite movie?",
    "What is your favorite hobby?",
    "What is your favorite cuisine?",
    "What is your favorite season?",
    "What is your favorite animal?",
    "What is your favorite color?",
    "What is your favorite song?",
    "What is your favorite TV show?",
    "What is your favorite holiday destination?",
    "What is your favorite type of music?",
    "What is your favorite gadget?",
    "What is your favorite childhood toy?",
    "What is your favorite type of weather?",
    "What is your favorite relaxation activity?",
    "What is your favorite language?",
    "What is your favorite type of exercise?",
    "What is your favorite mode of transportation?",
    "What is your favorite city?",
    "What is your favorite plant or flower?",
    "What is your favorite time of day?",
    "What is your favorite festival?",
    "What is your favorite ice cream flavor?",
    "What is your favorite board game?"
  ];

  final TextEditingController _topicController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectRandomQuestion();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Object? args = ModalRoute.of(context)?.settings.arguments;
    if (args != null && args is int) {
      _userId = args;
    }
    setState(() {
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _topicController.dispose();
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _selectRandomQuestion() {
    final Random random = Random();
    _selectedQuestion = _questions[random.nextInt(_questions.length)];
  }

  Future<void> _startGame() async {
    final String topic = _topicController.text.trim();

    if (topic.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter an answer'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _topicAnswer = topic;
    });

    try {
      // Generate words using LLM
      final List<String> words = await LLMService.generateWords(topic, _selectedQuestion);

      // Create anagrams
      final List<String> anagrams = words.map((word) => _makeAnagram(word)).toList();

      // Initialize controllers and hints
      _controllers = List.generate(
        words.length,
        (_) => TextEditingController(),
      );
      _hintsUsed = List.filled(words.length, false);
      _hints = words.map((word) => _generateHint(word)).toList();
      _submitted = List.filled(words.length, false);
      _timePerAnagram = List.filled(words.length, 0);

      // Set start times for all anagrams
      for (int i = 0; i < words.length; i++) {
        _anagramStartTimes[i] = DateTime.now();
      }

      // Start the game session in database
      final GameService gameService = GameService();
      await gameService.startGameSession(
        userId: _userId!,
        questionText: _selectedQuestion,
        topicAnswer: topic,
        relatedWords: words.sublist(0, 3), // First 3 are related
        randomWords: words.sublist(3), // Last 2 are random
        llmModel: 'google/gemini-pro-1.5',
      );

      setState(() {
        _originalWords = words;
        _anagrams = anagrams;
        _isGameStarted = true;
        _isLoading = false;
        _remainingSeconds = totalSeconds;
      });

      _startTimer();
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error starting game: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _makeAnagram(String word) {
    final List<String> letters = word.split('');

    // Shuffle multiple times to ensure it's different from original
    for (int i = 0; i < 10; i++) {
      letters.shuffle();
      final String shuffled = letters.join('');
      if (shuffled != word) {
        return shuffled;
      }
    }

    return letters.join('');
  }

  String _generateHint(String word) {
    if (word.isEmpty) return '';
    return "Starts with '${word[0].toUpperCase()}' and ends with '${word[word.length - 1]}'";
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _timer?.cancel();
          _endGame();
        }
      });
    });
  }

  void _useHint(int index) {
    setState(() {
      _hintsUsed[index] = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Hint: ${_hints[index]}'),
        backgroundColor: Colors.blue,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _submitSingleAnagram(int index) {
    if (_submitted[index]) return; // Already submitted

    final DateTime startTime = _anagramStartTimes[index] ?? DateTime.now();
    final int timeTaken = DateTime.now().difference(startTime).inSeconds;

    setState(() {
      _submitted[index] = true;
      _timePerAnagram[index] = timeTaken;
    });

    final String guess = _controllers[index].text.trim().toLowerCase();
    final String original = _originalWords[index].toLowerCase();
    final bool isCorrect = guess == original;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isCorrect
            ? '✅ Correct! (${timeTaken}s)'
            : '❌ Incorrect. Keep going!',
        ),
        backgroundColor: isCorrect ? Colors.green : Colors.orange,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _submitGuesses() async {
    _timer?.cancel();

    // Submit any unsubmitted anagrams
    for (int i = 0; i < _originalWords.length; i++) {
      if (!_submitted[i]) {
        _submitSingleAnagram(i);
      }
    }

    await _endGame();
  }

  Future<void> _endGame() async {
    // Calculate score
    double totalScore = 0;
    int correct = 0;

    for (int i = 0; i < _originalWords.length; i++) {
      final String guess = _controllers[i].text.trim().toLowerCase();
      final String original = _originalWords[i].toLowerCase();

      if (guess == original) {
        correct++;
        totalScore += _hintsUsed[i] ? 0.5 : 1.0;
      }
    }

    // Navigate to results
    if (mounted) {
      Navigator.pushReplacementNamed(
        context,
        '/results',
        arguments: {
          'userId': _userId,
          'score': totalScore,
          'correct': correct,
          'total': _originalWords.length,
          'timeUsed': totalSeconds - _remainingSeconds,
          'hintsUsed': _hintsUsed.where((h) => h).length,
          'originalWords': _originalWords,
          'guesses': _controllers.map((c) => c.text.trim()).toList(),
          'anagrams': _anagrams,
          'timePerAnagram': _timePerAnagram,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Anagram Challenge'),
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Loading game...'),
            ],
          ),
        ),
      );
    }

    if (!_isGameStarted) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Anagram Challenge'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.psychology,
                size: 80,
                color: Colors.purple,
              ),
              const SizedBox(height: 24),
              Text(
                'Answer the question to generate anagrams:',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    _selectedQuestion,
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _topicController,
                decoration: const InputDecoration(
                  labelText: 'Your one-word answer',
                  hintText: 'e.g., pizza, reading, beach',
                  prefixIcon: Icon(Icons.edit),
                ),
                textCapitalization: TextCapitalization.none,
                onSubmitted: (_) => _startGame(),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _startGame,
                child: const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('Start Game', style: TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'You\'ll have 90 seconds to solve 5 anagrams!\n3 related to your answer, 2 random.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    // Game screen
    return Scaffold(
      appBar: AppBar(
        title: const Text('Solve Anagrams'),
        automaticallyImplyLeading: false,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: _remainingSeconds <= 10 ? Colors.red : Colors.blue,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.timer, color: Colors.white, size: 20),
                const SizedBox(width: 4),
                Text(
                  '${_remainingSeconds}s',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      'Topic: "$_topicAnswer"',
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Remember: Only 3 out of 5 words are related!',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Anagram cards
            ...List.generate(_anagrams.length, (index) {
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Anagram ${index + 1}:',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _anagrams[index].toUpperCase(),
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                                color: Colors.purple,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _controllers[index],
                        decoration: const InputDecoration(
                          labelText: 'Your guess',
                          hintText: 'Enter the original word',
                        ),
                        textCapitalization: TextCapitalization.none,
                        enabled: !_submitted[index],
                        onSubmitted: (_) => _submitSingleAnagram(index),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton.icon(
                            onPressed: _hintsUsed[index] || _submitted[index]
                                ? null
                                : () => _useHint(index),
                            icon: const Icon(Icons.lightbulb),
                            label: Text(_hintsUsed[index] ? 'Hint Used' : 'Get Hint (-0.5)'),
                          ),
                          ElevatedButton.icon(
                            onPressed: _submitted[index]
                                ? null
                                : () => _submitSingleAnagram(index),
                            icon: Icon(
                              _submitted[index] ? Icons.check : Icons.send,
                            ),
                            label: Text(
                              _submitted[index]
                                  ? 'Submitted (${_timePerAnagram[index]}s)'
                                  : 'Submit',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _submitted[index]
                                  ? Colors.green
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      if (_hintsUsed[index])
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.info, size: 16, color: Colors.blue),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _hints[index],
                                  style: const TextStyle(color: Colors.blue),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: _submitGuesses,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
              child: const Text(
                'Submit Answers',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}