import 'package:flutter/painting.dart';
import 'package:serenia_app/core/serenia_colors.dart';
import 'package:serenia_app/features/dailycheckin/domain/check_in.dart';
import 'package:serenia_app/features/dailycheckin/domain/mood.dart';

enum DayMark {
  veryWell(
    label: 'muy bien',
    cardBackground: SereniaColors.verde50,
    cardBorder: SereniaColors.verde300,
    circle: SereniaColors.verde200,
    face: SereniaColors.verde900,
  ),
  soSo(
    label: 'más o menos',
    cardBackground: SereniaColors.durazno50,
    cardBorder: SereniaColors.durazno300,
    circle: SereniaColors.durazno200,
    face: SereniaColors.durazno900,
  ),
  notWell(
    label: 'no tan bien',
    cardBackground: SereniaColors.teal50,
    cardBorder: SereniaColors.teal200,
    circle: SereniaColors.teal100,
    face: SereniaColors.teal900,
  ),
  skipped(
    label: 'prefirió no responder',
    cardBackground: SereniaColors.durazno50,
    cardBorder: SereniaColors.durazno300,
    circle: SereniaColors.durazno200,
    face: SereniaColors.durazno900,
  ),
  missed(
    label: 'sin responder',
    cardBackground: SereniaColors.surface,
    cardBorder: SereniaColors.neutro200,
    circle: SereniaColors.neutro200,
    face: SereniaColors.neutro700,
  ),
  waiting(
    label: 'aún no',
    cardBackground: SereniaColors.surface,
    cardBorder: SereniaColors.neutro200,
    circle: SereniaColors.neutro200,
    face: SereniaColors.neutro700,
  );

  final String label;
  final Color cardBackground;
  final Color cardBorder;
  final Color circle;
  final Color face;

  const DayMark({
    required this.label,
    required this.cardBackground,
    required this.cardBorder,
    required this.circle,
    required this.face,
  });

  static DayMark of(CheckIn? checkIn) {
    if (checkIn == null || checkIn.isWaiting) return DayMark.waiting;
    if (checkIn.isSkipped) return DayMark.skipped;
    if (checkIn.isMissed) return DayMark.missed;
    return switch (checkIn.mood) {
      Mood.veryWell => DayMark.veryWell,
      Mood.soSo => DayMark.soSo,
      Mood.notWell => DayMark.notWell,
      null => DayMark.waiting,
    };
  }

  Mood? get mood {
    return switch (this) {
      DayMark.veryWell => Mood.veryWell,
      DayMark.soSo => Mood.soSo,
      DayMark.notWell => Mood.notWell,
      _ => null,
    };
  }

  Color get historyCircle {
    return switch (this) {
      DayMark.skipped => SereniaColors.neutro200,
      DayMark.missed => SereniaColors.warningBg,
      _ => circle,
    };
  }

  Color get historyFace {
    return switch (this) {
      DayMark.skipped => SereniaColors.neutro700,
      DayMark.missed => SereniaColors.warningText,
      _ => face,
    };
  }
}
