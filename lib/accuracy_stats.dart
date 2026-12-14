class AccuracyEntry {
  const AccuracyEntry(this.category, this.correct, this.total, {this.playedAt});

  final String category;
  final int correct;
  final int total;
  final DateTime? playedAt;

  double get fraction => total == 0 ? 0 : correct / total;
  String get percentage => '${(fraction * 100).round()}%';
}

class AccuracyStats {
  AccuracyStats(this.categories, this.recent);

  final List<AccuracyEntry> categories;
  final List<AccuracyEntry> recent;

  // Count individual answers so a five-question game weighs less than a long one.
  late final overall = AccuracyEntry(
    'Overall',
    categories.fold<int>(0, (sum, row) => sum + row.correct),
    categories.fold<int>(0, (sum, row) => sum + row.total),
  );
}
