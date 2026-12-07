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
