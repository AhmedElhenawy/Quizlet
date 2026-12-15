import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_spacing.dart';
import 'game_settings.dart';
import 'match_result.dart';
import 'player_store.dart';
import 'profile_view_model.dart';
import 'results_screen.dart';
import 'round_score.dart';
import 'sample_questions.dart';
import 'trivia_api.dart';
import 'trivia_question.dart';
import 'trivia_repository.dart';

class QuestionScreen extends StatefulWidget {
  const QuestionScreen({
    super.key,
    required this.settings,
    this.loadQuestions,
    this.challengeId,
    this.dailyOwnerUid,
    this.dailyDate,
    this.onSaved,
  }) : assert(challengeId == null || loadQuestions != null),
       assert((dailyOwnerUid == null) == (dailyDate == null));

  final GameSettings settings;
  final Future<List<TriviaQuestion>> Function(GameSettings)? loadQuestions;
  final String? challengeId;
  final String? dailyOwnerUid;
  final DateTime? dailyDate;
  final VoidCallback? onSaved;

  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen> {
  static const _questionSeconds = 20;

  final _scroll = ScrollController();
  final _trivia = TriviaRepository();
  final _usedFiftyFifty = <int>{};
  final _usedSkip = <int>{};
  final _hiddenAnswers = <String>{};
  final _answers = <MatchAnswer>[];
  late final _players = widget.settings.playerNames.isEmpty
      ? ['You']
      : widget.settings.playerNames;
  late final _scores = List.generate(_players.length, (_) => RoundScore());

  var _questions = <TriviaQuestion>[];
  Timer? _timer;
  String? _error;
  String? _selectedAnswer;
  String? _feedback;
  int _index = 0;
  int _secondsLeft = _questionSeconds;
  bool _usingSamples = false;
  bool _offline = false;
  bool _roundFinished = false;
  late final LocalPlayer _owner;

  int get _player => _index % _players.length;
  RoundScore get _score => _scores[_player];
  TriviaQuestion get _question => _questions[_index];
  bool get _isPack =>
      widget.loadQuestions != null && widget.challengeId == null;

  @override
  void initState() {
    super.initState();
    _owner = context.read<ProfileViewModel>().player!;
    _loadQuestions();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _loadQuestions() async {
    try {
      final load = widget.loadQuestions;
      final round = load == null
          ? await _trivia.loadRound(widget.settings)
          : (questions: await load(widget.settings), offline: false);
      if (!mounted) return;
      if (round.questions.isEmpty) {
        throw const TriviaException('No questions could be loaded.');
      }
      setState(() {
        _questions = round.questions;
        _offline = round.offline;
      });
      _startTimer();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = _isPack
            ? 'Could not open this question pack.'
            : widget.challengeId != null
            ? 'Could not load this challenge. Try again online.'
            : error is TriviaException
            ? error.message
            : 'Could not load questions. Check your connection and try again.';
      });
    }
  }

  void _playSamples() {
    if (_error == null) return;
    setState(() {
      _error = null;
      _usingSamples = true;
      _offline = false;
      _questions = sampleQuestions;
    });
    _startTimer();
  }

  void _startTimer() {
    // Only count a question when it is shown, in case the player leaves early.
    if (_offline) {
      _trivia.markShown(_question).catchError((Object error) {
        debugPrint('Could not update offline progress: $error');
      });
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (timer.tick >= _questionSeconds) {
        setState(() => _secondsLeft = 0);
        _finishQuestion();
      } else {
        setState(() => _secondsLeft = _questionSeconds - timer.tick);
      }
    });
  }

  void _finishQuestion([String? answer]) {
    if (_feedback != null) return;
    _timer?.cancel();
    final correct = answer == _question.correctAnswer;
    final outcome = switch ((correct, answer, _secondsLeft)) {
      (true, _, _) => AnswerOutcome.correct,
      (_, _, 0) => AnswerOutcome.timedOut,
      (_, null, _) => AnswerOutcome.skipped,
      _ => AnswerOutcome.incorrect,
    };
    setState(() {
      _selectedAnswer = answer;
      final points = _score.record(outcome, _secondsLeft);
      _feedback = correct ? 'Correct! +$points pts' : outcome.label;
      _answers.add(
        MatchAnswer(
          playerIndex: _player,
          question: _question.text,
          selectedAnswer: answer,
          correctAnswer: _question.correctAnswer,
          outcome: outcome,
          seconds: _questionSeconds - _secondsLeft,
        ),
      );
    });
  }

  void _useFiftyFifty() {
    final wrongAnswers =
        _question.answers
            .where((answer) => answer != _question.correctAnswer)
            .toList()
          ..shuffle();
    setState(() {
      _usedFiftyFifty.add(_player);
      _hiddenAnswers.addAll(wrongAnswers.take(2));
    });
  }

  void _skipQuestion() {
    _usedSkip.add(_player);
    _finishQuestion();
  }

  void _nextQuestion() {
    if (_feedback == null || _roundFinished) return;
    if (_index + 1 == _questions.length) {
      _roundFinished = true;
      final result = MatchResult(
        playedAt: DateTime.now(),
        category: _usingSamples ? 'Mixed trivia' : widget.settings.category,
        difficulty: _usingSamples
            ? 'Mixed difficulty'
            : widget.settings.difficulty,
        isSample: _usingSamples,
        players: [
          for (var index = 0; index < _players.length; index++)
            MatchPlayer(name: _players[index], score: _scores[index].total),
        ],
        answers: _answers,
      );
      Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute<void>(
          builder: (_) => ResultsScreen(
            result: result,
            owner: _owner,
            isPack: _isPack,
            challengeId: widget.challengeId,
            dailyOwnerUid: widget.dailyOwnerUid,
            dailyDate: widget.dailyDate,
            onSaved: widget.onSaved,
          ),
        ),
      );
      return;
    }
    setState(() {
      _index++;
      _secondsLeft = _questionSeconds;
      _selectedAnswer = null;
      _feedback = null;
      _hiddenAnswers.clear();
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = _error;
    return Scaffold(
      appBar: AppBar(title: const Text('Question')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide =
                constraints.maxWidth >= 600 ||
                MediaQuery.orientationOf(context) == Orientation.landscape;
            final compact = wide && constraints.maxHeight < 420;
            return SingleChildScrollView(
              controller: _scroll,
              padding: EdgeInsets.all(
                compact ? context.gaps.small : context.gaps.large,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: compact ? context.gaps.small : context.gaps.large,
                    children: [
                      if (error != null) ...[
                        Text(error),
                        FilledButton(
                          onPressed: () {
                            if (_error == null) return;
                            setState(() => _error = null);
                            _loadQuestions();
                          },
                          child: const Text('Try again'),
                        ),
                        if (widget.loadQuestions == null)
                          OutlinedButton(
                            onPressed: _playSamples,
                            child: const Text('Play a 5-question sample round'),
                          ),
                      ] else if (_questions.isEmpty) ...[
                        const Center(child: CircularProgressIndicator()),
                        const Text(
                          'Loading questions…',
                          textAlign: TextAlign.center,
                        ),
                      ] else
                        ..._buildQuestion(theme, wide, compact),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildQuestion(ThemeData theme, bool wide, bool compact) {
    final colors = theme.colorScheme;
    final answered = _feedback != null;
    final options = [
      for (var index = 0; index < _question.answers.length; index++)
        if (!_hiddenAnswers.contains(_question.answers[index]))
          _buildAnswer(theme, index),
    ];

    return [
      Wrap(
        spacing: context.gaps.large,
        runSpacing: context.gaps.small,
        children: [
          Text('Question ${_index + 1} of ${_questions.length}'),
          if (_players.length > 1) Text('${_players[_player]}’s turn'),
          Text('Score ${_score.total}'),
          Text('${_secondsLeft}s left'),
          if (_score.streak > 0)
            Text(
              '${_score.streak} in a row',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.primary,
              ),
            ),
        ],
      ),
      LinearProgressIndicator(
        value: _secondsLeft / _questionSeconds,
        semanticsLabel: 'Time left',
        semanticsValue: '$_secondsLeft seconds',
      ),
      Card(
        margin: EdgeInsets.zero,
        color: colors.primaryContainer,
        child: Padding(
          padding: EdgeInsets.all(
            compact ? context.gaps.small : context.gaps.large,
          ),
          child: Text(
            _question.text,
            style:
                (compact
                        ? theme.textTheme.titleMedium
                        : theme.textTheme.titleLarge)
                    ?.copyWith(color: colors.onPrimaryContainer),
          ),
        ),
      ),
      if (wide)
        for (var index = 0; index < options.length; index += 2)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: context.gaps.medium,
            children: [
              Expanded(child: options[index]),
              Expanded(
                child: index + 1 < options.length
                    ? options[index + 1]
                    : const SizedBox.shrink(),
              ),
            ],
          )
      else
        ...options,
      if (answered) ...[
        if (_score.streakBonus > 0)
          Row(
            spacing: context.gaps.small,
            children: [
              Icon(Icons.local_fire_department, color: colors.primary),
              Expanded(
                child: Text(
                  'Includes +${_score.streakBonus} streak bonus',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colors.primary,
                  ),
                ),
              ),
            ],
          ),
        Text(
          '$_feedback · Correct answer: ${_question.correctAnswer}',
          style: theme.textTheme.bodyLarge,
          semanticsLabel:
              '$_feedback. Correct answer: ${_question.correctAnswer}',
        ),
        FilledButton(
          onPressed: _nextQuestion,
          child: Text(
            _index + 1 == _questions.length ? 'Finish round' : 'Next question',
          ),
        ),
      ] else
        Wrap(
          spacing: context.gaps.medium,
          children: [
            OutlinedButton(
              onPressed: _usedFiftyFifty.contains(_player)
                  ? null
                  : _useFiftyFifty,
              child: const Text('50/50'),
            ),
            OutlinedButton(
              onPressed: _usedSkip.contains(_player) ? null : _skipQuestion,
              child: const Text('Skip'),
            ),
          ],
        ),
      Text(
        _usingSamples
            ? 'Sample round'
            : _isPack
            ? 'Custom question pack'
            : widget.challengeId != null
            ? 'Friend challenge'
            : _offline
            ? 'Offline · Saved questions from Open Trivia Database'
            : 'Questions from Open Trivia Database',
        style: theme.textTheme.bodySmall,
      ),
    ];
  }

  Widget _buildAnswer(ThemeData theme, int index) {
    final answer = _question.answers[index];
    final answered = _feedback != null;
    final correct = answered && answer == _question.correctAnswer;
    final wrong = answered && answer == _selectedAnswer && !correct;
    final colors = theme.colorScheme;

    return OutlinedButton(
      onPressed: answered ? null : () => _finishQuestion(answer),
      style: OutlinedButton.styleFrom(
        alignment: Alignment.centerLeft,
        minimumSize: const Size.fromHeight(52),
        padding: EdgeInsets.symmetric(
          horizontal: context.gaps.large,
          vertical: context.gaps.medium,
        ),
        disabledForegroundColor: correct
            ? colors.onSecondaryContainer
            : wrong
            ? colors.onErrorContainer
            : colors.onSurface,
        disabledBackgroundColor: correct
            ? colors.secondaryContainer
            : wrong
            ? colors.errorContainer
            : null,
      ),
      child: Text('${String.fromCharCode(65 + index)}. $answer'),
    );
  }
}
