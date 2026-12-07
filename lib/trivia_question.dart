class TriviaQuestion {
  const TriviaQuestion({
    required this.text,
    required this.answers,
    required this.correctAnswer,
  });

  factory TriviaQuestion.fromJson(Map<String, dynamic> json) {
    final correct = Uri.decodeComponent(json['correct_answer'] as String);
    final answers = [
      correct,
      ...((json['incorrect_answers'] as List).cast<String>()).map(
        Uri.decodeComponent,
      ),
    ];
    answers.shuffle();
    return TriviaQuestion(
      text: Uri.decodeComponent(json['question'] as String),
      answers: List.unmodifiable(answers),
      correctAnswer: correct,
    );
  }

  final String text;
  final List<String> answers;
  final String correctAnswer;
}
