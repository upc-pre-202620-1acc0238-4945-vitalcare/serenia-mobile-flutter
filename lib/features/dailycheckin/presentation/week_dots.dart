import 'package:flutter/material.dart';
import 'package:serenia_app/core/serenia_colors.dart';
import 'package:serenia_app/core/widgets/dashed_border.dart';
import 'package:serenia_app/features/dailycheckin/domain/mood.dart';
import 'package:serenia_app/features/dailycheckin/presentation/check_in_date_format.dart';
import 'package:serenia_app/features/dailycheckin/presentation/day_mark.dart';
import 'package:serenia_app/features/dailycheckin/presentation/mood_face.dart';

class WeekDots extends StatelessWidget {
  final List<DayMark?> _days;

  const new(this._days, {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (int index = 0; index < DateTime.daysPerWeek; index++)
          DayDot(
            index: index,
            mark: index < _days.length ? _days[index] : null,
          ),
      ],
    );
  }
}

class DayDot extends StatelessWidget {
  final int _index;
  final DayMark? _mark;

  const new({super.key, required this._index, this._mark});

  static const double _size = 34;

  bool get _hasAnswer {
    return _mark != null && _mark != DayMark.waiting && _mark != DayMark.missed;
  }

  @override
  Widget build(BuildContext context) {
    final String weekday = CheckInDateFormat.capitalize(
      CheckInDateFormat.weekdays[_index],
    );
    final String state = _hasAnswer ? _mark!.label : DayMark.waiting.label;
    return Semantics(
      label: '$weekday: $state',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          _hasAnswer ? _filled(_mark!) : _empty(),
          Text(
            CheckInDateFormat.weekdayLetters[_index],
            style: const TextStyle(
              color: SereniaColors.neutro700,
              fontSize: 13,
              height: 16 / 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _empty() {
    return const DashedBorder(
      color: SereniaColors.neutro300,
      circle: true,
      child: SizedBox.square(dimension: _size),
    );
  }

  Widget _filled(DayMark mark) {
    final (Color background, Widget icon) = switch (mark) {
      DayMark.veryWell => (
        SereniaColors.verde500,
        const Icon(
          Icons.check_rounded,
          color: SereniaColors.neutro50,
          size: 20,
        ),
      ),
      DayMark.soSo => (
        SereniaColors.durazno300,
        const Icon(
          Icons.remove_rounded,
          color: SereniaColors.durazno900,
          size: 20,
        ),
      ),
      DayMark.notWell => (
        SereniaColors.teal100,
        const MoodFace(Mood.notWell, color: SereniaColors.teal800, size: 22),
      ),
      _ => (
        SereniaColors.neutro200,
        const Icon(
          Icons.bedtime_outlined,
          color: SereniaColors.neutro700,
          size: 18,
        ),
      ),
    };
    return Container(
      width: _size,
      height: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: icon,
    );
  }
}
