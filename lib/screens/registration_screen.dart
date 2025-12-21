import 'package:flutter/material.dart';
import '../services/game_service.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _professionController = TextEditingController();
  final TextEditingController _yearsController = TextEditingController();

  String _selectedAgeRange = '18-25';
  String _selectedEducation = 'Bachelor\'s';
  String _selectedLanguage = 'English';
  String? _selectedGender;

  bool _isLoading = false;
  bool _isInitializing = true;
  final GameService _gameService = GameService();

  final List<String> _ageRanges = ['18-25', '26-35', '36-45', '46-55', '56+', 'Prefer not to say'];
  final List<String> _educationLevels = ['High School', 'Bachelor\'s', 'Master\'s', 'PhD', 'Other'];
  final List<String> _languages = ['English', 'Spanish', 'French', 'German', 'Chinese', 'Other'];
  final List<String> _genders = ['Male', 'Female', 'Non-binary', 'Prefer not to say'];

  @override
  void initState() {
    super.initState();
    _initializeDatabase();
  }

  Future<void> _initializeDatabase() async {
    try {
      await _gameService.initialize();
      if (mounted) {
        setState(() {
          _isInitializing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isInitializing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to initialize database: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _professionController.dispose();
    _yearsController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final int userId = await _gameService.registerUser(
          username: _usernameController.text.trim(),
          email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
          profession: _professionController.text.trim(),
          yearsOfExperience: int.parse(_yearsController.text),
          ageRange: _selectedAgeRange,
          educationLevel: _selectedEducation,
          nativeLanguage: _selectedLanguage,
          gender: _selectedGender,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Registration successful!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );

          await Future.delayed(const Duration(milliseconds: 500));

          if (mounted) {
            Navigator.pushReplacementNamed(
              context,
              '/questionnaire',
              arguments: userId,
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Registration error: ${e.toString()}'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 5),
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
        title: const Text('Registration'),
      ),
      body: _isInitializing
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Initializing database...'),
                ],
              ),
            )
          : _isLoading
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Registering user...'),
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
                          'Tell us about yourself',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'This helps us understand player demographics for research.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onBackground.withOpacity(0.6),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Username
                        TextFormField(
                          controller: _usernameController,
                          decoration: const InputDecoration(
                            labelText: 'Username *',
                            prefixIcon: Icon(Icons.person),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter a username';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Email (optional)
                        TextFormField(
                          controller: _emailController,
                          decoration: const InputDecoration(
                            labelText: 'Email (optional)',
                            prefixIcon: Icon(Icons.email),
                          ),
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 16),

                        // Profession
                        TextFormField(
                          controller: _professionController,
                          decoration: const InputDecoration(
                            labelText: 'Profession *',
                            prefixIcon: Icon(Icons.work),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your profession';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Years of Experience
                        TextFormField(
                          controller: _yearsController,
                          decoration: const InputDecoration(
                            labelText: 'Years of Experience *',
                            prefixIcon: Icon(Icons.timeline),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter years of experience';
                            }
                            if (int.tryParse(value) == null) {
                              return 'Please enter a valid number';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Age Range
                        DropdownButtonFormField<String>(
                          value: _selectedAgeRange,
                          decoration: const InputDecoration(
                            labelText: 'Age Range *',
                            prefixIcon: Icon(Icons.cake),
                          ),
                          items: _ageRanges.map((String range) {
                            return DropdownMenuItem<String>(
                              value: range,
                              child: Text(range),
                            );
                          }).toList(),
                          onChanged: (String? value) {
                            setState(() {
                              _selectedAgeRange = value!;
                            });
                          },
                        ),
                        const SizedBox(height: 16),

                        // Education Level
                        DropdownButtonFormField<String>(
                          value: _selectedEducation,
                          decoration: const InputDecoration(
                            labelText: 'Education Level *',
                            prefixIcon: Icon(Icons.school),
                          ),
                          items: _educationLevels.map((String level) {
                            return DropdownMenuItem<String>(
                              value: level,
                              child: Text(level),
                            );
                          }).toList(),
                          onChanged: (String? value) {
                            setState(() {
                              _selectedEducation = value!;
                            });
                          },
                        ),
                        const SizedBox(height: 16),

                        // Native Language
                        DropdownButtonFormField<String>(
                          value: _selectedLanguage,
                          decoration: const InputDecoration(
                            labelText: 'Native Language *',
                            prefixIcon: Icon(Icons.language),
                          ),
                          items: _languages.map((String language) {
                            return DropdownMenuItem<String>(
                              value: language,
                              child: Text(language),
                            );
                          }).toList(),
                          onChanged: (String? value) {
                            setState(() {
                              _selectedLanguage = value!;
                            });
                          },
                        ),
                        const SizedBox(height: 16),

                        // Gender (optional)
                        DropdownButtonFormField<String>(
                          value: _selectedGender,
                          decoration: const InputDecoration(
                            labelText: 'Gender (optional)',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          items: _genders.map((String gender) {
                            return DropdownMenuItem<String>(
                              value: gender,
                              child: Text(gender),
                            );
                          }).toList(),
                          onChanged: (String? value) {
                            setState(() {
                              _selectedGender = value;
                            });
                          },
                        ),
                        const SizedBox(height: 32),

                        // Submit Button
                        ElevatedButton(
                          onPressed: _isLoading ? null : _register,
                          child: const Text('Continue'),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}