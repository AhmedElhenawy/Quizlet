import 'package:flutter/material.dart';

// Both themes use the same spacing so switching themes doesn't move the layout.
class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing({this.unit = 4});

  final double unit;

  double get tiny => unit;
  double get small => unit * 2;
  double get medium => unit * 3;
  double get large => unit * 4;
  double get extraLarge => unit * 6;
  EdgeInsets get padding => EdgeInsets.all(large);

  @override
  AppSpacing copyWith({double? unit}) => AppSpacing(unit: unit ?? this.unit);

  @override
  AppSpacing lerp(AppSpacing? other, double t) {
    if (other == null) return this;
    return AppSpacing(unit: unit + (other.unit - unit) * t);
  }
}

extension QuizSpacing on BuildContext {
  AppSpacing get gaps => Theme.of(this).extension<AppSpacing>()!;
}
