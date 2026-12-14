import 'dart:math';

import 'match_result.dart';

class RoundScore {
  int total = 0;
  int streak = 0;

  // The first correct answer starts the streak. The next five add 2 points each.
  int get streakBonus => streak < 2 ? 0 : min(10, (streak - 1) * 2);

  int record(AnswerOutcome outcome, int secondsLeft) {
    if (outcome != AnswerOutcome.correct) {
      streak = 0;
      return 0;
    }

    streak++;
    final points = 10 + secondsLeft + streakBonus;
    total += points;
    return points;
  }
}
