import 'package:flutter/material.dart';
import '../services/game_service.dart';

class QuestionnaireScreen extends StatefulWidget {
  const QuestionnaireScreen({super.key});

  @override
  State<QuestionnaireScreen> createState() => _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends State<QuestionnaireScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  String _cognitiveGamesFrequency = 'Sometimes';
  String _wordGameExperience = 'Intermediate';
  String _languageProficiency = 'Native';
  double _readingHours = 2.0;
  bool _puzzleSolvingHobby = false;
  String? _educationField;
  bool _technicalBackground = false;
  bool _playsCrosswords = false;
  bool _playsScrabble = false;
  bool _playsWordle = false;

  bool _isLoading = false;
  int? _userId;

  final TextEditingController _educationFieldController = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Get userId from navigation arguments
    final Object? args = ModalRoute.of(context)?.settings.arguments;
    if (args != null && args is int) {
      _userId = args;
    }
  }

  @override
  void dispose() {
    _educationFieldController.dispose();
    super.dispose();
  }

  Future<void> _submitQuestionnaire() async {
    if (_formKey.currentState!.validate()) {
      if (_userId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error: User ID not found'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      setState(() {
        _isLoading = true;
      });

      try {
        final GameService gameService = GameService();

        await gameService.saveQuestionnaire(
          userId: _userId!,
          cognitiveGamesFrequency: _cognitiveGamesFrequency,
          wordGameExperience: _wordGameExperience,
          primaryLanguageProficiency: _languageProficiency,
          dailyReadingHours: _readingHours,
          puzzleSolvingHobby: _puzzleSolvingHobby,
          educationField: _educationFieldController.text.trim().isEmpty
              ? null
              : _educationFieldController.text.trim(),
          technicalBackground: _technicalBackground,
          playsCrosswords: _playsCrosswords,
          playsScrabble: _playsScrabble,
          playsWordle: _playsWordle,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Questionnaire saved!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );

          await Future.delayed(const Duration(milliseconds: 500));

          if (mounted) {
            Navigator.pushReplacementNamed(
              context,
              '/game',
              arguments: _userId,
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gaming Experience'),
        automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Saving your responses...'),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Tell us about your gaming experience',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'This helps us understand your word puzzle background.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onBackground.withOpacity(0.6),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Cognitive Games Frequency
                    const Text(
                      'How often do you play cognitive/brain games?',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _cognitiveGamesFrequency,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.games),
                      ),
                      items: ['Never', 'Rarely', 'Sometimes', 'Often', 'Daily']
                          .map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: (String? value) {
                        setState(() {
                          _cognitiveGamesFrequency = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 20),

                    // Word Game Experience
                    const Text(
                      'What is your word game experience level?',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _wordGameExperience,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.psychology),
                      ),
                      items: ['None', 'Beginner', 'Intermediate', 'Advanced', 'Expert']
                          .map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: (String? value) {
                        setState(() {
                          _wordGameExperience = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 20),

                    // Language Proficiency
                    const Text(
                      'Primary language proficiency:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _languageProficiency,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.translate),
                      ),
                      items: ['Native', 'Fluent', 'Intermediate', 'Basic']
                          .map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: (String? value) {
                        setState(() {
                          _languageProficiency = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 20),

                    // Reading Hours
                    Text(
                      'Daily reading hours: ${_readingHours.toStringAsFixed(1)} hours',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Slider(
                      value: _readingHours,
                      min: 0,
                      max: 8,
                      divisions: 16,
                      label: '${_readingHours.toStringAsFixed(1)} hrs',
                      onChanged: (double value) {
                        setState(() {
                          _readingHours = value;
                        });
                      },
                    ),
                    const SizedBox(height: 20),

                    // Education Field
                    const Text(
                      'Field of education (optional):',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _educationFieldController,
                      decoration: const InputDecoration(
                        hintText: 'e.g., Computer Science, Literature',
                        prefixIcon: Icon(Icons.school),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Checkboxes Section
                    const Text(
                      'Select all that apply:',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 12),

                    CheckboxListTile(
                      title: const Text('I enjoy puzzle solving as a hobby'),
                      value: _puzzleSolvingHobby,
                      onChanged: (bool? value) {
                        setState(() {
                          _puzzleSolvingHobby = value ?? false;
                        });
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                    ),

                    CheckboxListTile(
                      title: const Text('I have a technical/STEM background'),
                      value: _technicalBackground,
                      onChanged: (bool? value) {
                        setState(() {
                          _technicalBackground = value ?? false;
                        });
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                    ),

                    CheckboxListTile(
                      title: const Text('I play crossword puzzles'),
                      value: _playsCrosswords,
                      onChanged: (bool? value) {
                        setState(() {
                          _playsCrosswords = value ?? false;
                        });
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                    ),

                    CheckboxListTile(
                      title: const Text('I play Scrabble'),
                      value: _playsScrabble,
                      onChanged: (bool? value) {
                        setState(() {
                          _playsScrabble = value ?? false;
                        });
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                    ),

                    CheckboxListTile(
                      title: const Text('I play Wordle'),
                      value: _playsWordle,
                      onChanged: (bool? value) {
                        setState(() {
                          _playsWordle = value ?? false;
                        });
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                    ),

                    const SizedBox(height: 32),

                    // Submit Button
                    ElevatedButton(
                      onPressed: _isLoading ? null : _submitQuestionnaire,
                      child: const Text('Start Game'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}