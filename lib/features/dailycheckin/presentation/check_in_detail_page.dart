import 'package:flutter/material.dart';
import 'package:serenia_app/core/serenia_colors.dart';
import 'package:serenia_app/core/serenia_dimens.dart';
import 'package:serenia_app/core/widgets/back_link.dart';
import 'package:serenia_app/core/widgets/screen_header.dart';
import 'package:serenia_app/core/widgets/serenia_card.dart';
import 'package:serenia_app/features/dailycheckin/domain/check_in.dart';
import 'package:serenia_app/features/dailycheckin/presentation/check_in_date_format.dart';
import 'package:serenia_app/features/dailycheckin/presentation/check_in_presentation.dart';
import 'package:serenia_app/features/dailycheckin/presentation/check_in_status_card.dart';
import 'package:serenia_app/features/dailycheckin/presentation/day_mark.dart';
import 'package:serenia_app/features/dailycheckin/presentation/week_dots.dart';

class CheckInDetailPage extends StatelessWidget {
  final CheckIn _checkIn;
  final List<DayMark?> _week;

  const new({super.key, required this._checkIn, required this._week});

  @override
  Widget build(BuildContext context) {
    final CheckInTexts texts = CheckInTexts.detail(_checkIn);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            SereniaSpacing.screen,
            SereniaSpacing.sm,
            SereniaSpacing.screen,
            SereniaSpacing.md,
          ),
          children: [
            const BackLink(parent: 'Historial'),
            const SizedBox(height: SereniaSpacing.gap),
            ScreenHeader(title: CheckInDateFormat.longDate(_checkIn.date)),
            const SizedBox(height: SereniaSpacing.gap),
            CheckInStatusCard(
              overline: 'Cómo amaneció',
              mark: DayMark.of(_checkIn),
              title: texts.title,
              body: texts.body,
              question: texts.question,
            ),
            const SizedBox(height: SereniaSpacing.gap),
            SereniaCard(
              padding: const EdgeInsets.all(SereniaSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: SereniaSpacing.tight,
                children: [
                  Semantics(
                    header: true,
                    child: const Text(
                      'Esa semana',
                      style: TextStyle(
                        color: SereniaColors.text,
                        fontSize: 16,
                        height: 22 / 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  WeekDots(_week),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
