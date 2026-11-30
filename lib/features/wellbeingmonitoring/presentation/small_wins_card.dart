import 'package:flutter/material.dart';
import 'package:serenia_app/core/serenia_colors.dart';
import 'package:serenia_app/core/serenia_dimens.dart';
import 'package:serenia_app/core/widgets/serenia_card.dart';
import 'package:serenia_app/features/dailycheckin/presentation/day_mark.dart';
import 'package:serenia_app/features/dailycheckin/presentation/week_dots.dart';

class SmallWinsCard extends StatelessWidget {
  final List<DayMark?> _week;
  final String? _goodDaysCount;
  final String? _goodDaysText;
  final String? _emptyText;

  const new({
    super.key,
    required this._week,
    this._goodDaysCount,
    this._goodDaysText,
    this._emptyText,
  });

  @override
  Widget build(BuildContext context) {
    return SereniaCard(
      padding: const EdgeInsets.all(SereniaSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: SereniaSpacing.gap,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: SereniaSpacing.sm,
            runSpacing: SereniaSpacing.xxs,
            children: [
              Semantics(
                header: true,
                child: const Text(
                  'Pequeñas victorias',
                  style: TextStyle(
                    color: SereniaColors.text,
                    fontSize: 18,
                    height: 24 / 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (_goodDaysCount != null)
                Text(
                  _goodDaysCount,
                  style: const TextStyle(
                    color: SereniaColors.verde800,
                    fontSize: 15,
                    height: 20 / 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
            ],
          ),
          WeekDots(_week),
          if (_emptyText != null)
            Text(
              _emptyText,
              style: const TextStyle(
                color: SereniaColors.neutro700,
                fontSize: 15,
                height: 20 / 15,
              ),
            ),
          if (_goodDaysText != null)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: SereniaSpacing.gap,
                vertical: SereniaSpacing.tight,
              ),
              decoration: BoxDecoration(
                color: SereniaColors.durazno100,
                borderRadius: BorderRadius.circular(SereniaRadius.sm),
              ),
              child: Row(
                spacing: SereniaSpacing.sm,
                children: [
                  const Icon(
                    Icons.star_outline_rounded,
                    color: SereniaColors.durazno800,
                    size: 20,
                  ),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: _goodDaysText,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          const TextSpan(text: ' amaneció muy bien'),
                        ],
                      ),
                      style: const TextStyle(
                        color: SereniaColors.text,
                        fontSize: 15,
                        height: 20 / 15,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
