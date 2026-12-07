import 'package:flutter/material.dart';

class GameSettings {
  const GameSettings({
    required this.category,
    required this.difficulty,
    required this.questionCount,
    required this.playerNames,
  });

  final String category;
  final String difficulty;
  final int questionCount;
  final List<String> playerNames;
}

class GameSetupScreen extends StatefulWidget {
  const GameSetupScreen({super.key, this.onStart});

  final ValueChanged<GameSettings>? onStart;

  @override
  State<GameSetupScreen> createState() => _GameSetupScreenState();
}

class _GameSetupScreenState extends State<GameSetupScreen> {
  final _formKey = GlobalKey<FormState>();

  // The controllers stay here so switching layouts keeps the player names.
  final _names = List.generate(4, (_) => TextEditingController());

  String _category = 'Any category';
  String _difficulty = 'Any difficulty';
  int _questionCount = 10;
  int _playerCount = 2;
  bool _passAndPlay = false;

  @override
  void dispose() {
    for (final controller in _names) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _validateName(String? text) {
    final name = text?.trim().toLowerCase() ?? '';
    if (name.isEmpty) return 'Enter a player name';

    final matchingNames = _names
        .take(_playerCount)
        .where((controller) => controller.text.trim().toLowerCase() == name);
    return matchingNames.length > 1 ? 'Use a different name' : null;
  }

  void _startQuiz() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final settings = GameSettings(
      category: _category,
      difficulty: _difficulty,
      questionCount: _questionCount,
      playerNames: _passAndPlay
          ? List.unmodifiable(
              _names.take(_playerCount).map((name) => name.text.trim()),
            )
          : const [],
    );

    final onStart = widget.onStart;
    if (onStart != null) {
      onStart(settings);
    } else {
      // The question screen will use these settings once it is added.
      final mode = _passAndPlay
          ? '${settings.playerNames.length} players'
          : 'Solo';
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('$mode · ${settings.questionCount} questions ready'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Game Setup'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 600;
            final quizOptions = _buildQuizOptions(theme);
            final playerOptions = _buildPlayerOptions(theme);

            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 880),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Choose your round',
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        const Text('Pick your questions and who’s playing.'),
                        const SizedBox(height: 16),
                        if (wide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: quizOptions),
                              const SizedBox(width: 16),
                              Expanded(child: playerOptions),
                            ],
                          )
                        else ...[
                          quizOptions,
                          const SizedBox(height: 16),
                          playerOptions,
                        ],
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _startQuiz,
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text('Start quiz'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildQuizOptions(ThemeData theme) {
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(
              'Questions',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            // Sample categories for the milestone 1 layout.
            _dropdown('Category', _category, [
              'Any category',
              'General Knowledge',
              'Science',
              'Geography',
              'History',
            ], (value) => _category = value),
            _dropdown('Difficulty', _difficulty, [
              'Any difficulty',
              'Easy',
              'Medium',
              'Hard',
            ], (value) => _difficulty = value),
            _dropdown('Question count', _questionCount, [
              for (var count = 5; count <= 50; count += 5) count,
            ], (value) => _questionCount = value),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayerOptions(ThemeData theme) {
    return Card(
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(
              'Players',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSecondaryContainer,
              ),
            ),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Solo')),
                ButtonSegment(value: true, label: Text('Pass-and-play')),
              ],
              selected: {_passAndPlay},
              onSelectionChanged: (value) =>
                  setState(() => _passAndPlay = value.first),
            ),
            if (_passAndPlay) ...[
              _dropdown('Number of players', _playerCount, [
                2,
                3,
                4,
              ], (value) => _playerCount = value),
              for (var index = 0; index < _playerCount; index++)
                TextFormField(
                  controller: _names[index],
                  decoration: InputDecoration(labelText: 'Player ${index + 1}'),
                  textCapitalization: TextCapitalization.words,
                  validator: _validateName,
                ),
            ] else
              Text(
                'Play on your own.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSecondaryContainer,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _dropdown<T>(
    String label,
    T selected,
    List<T> choices,
    ValueChanged<T> onChanged,
  ) {
    return DropdownButtonFormField<T>(
      initialValue: selected,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final choice in choices)
          DropdownMenuItem<T>(value: choice, child: Text('$choice')),
      ],
      onChanged: (value) {
        if (value != null) setState(() => onChanged(value));
      },
    );
  }
}
