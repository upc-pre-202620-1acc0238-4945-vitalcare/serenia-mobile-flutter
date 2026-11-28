import 'package:flutter/material.dart';
import 'package:serenia_app/core/serenia_colors.dart';
import 'package:serenia_app/core/serenia_dimens.dart';
import 'package:serenia_app/core/widgets/serenia_card.dart';
import 'package:serenia_app/features/dailycheckin/presentation/day_mark.dart';
import 'package:serenia_app/features/dailycheckin/presentation/mood_face.dart';

class HistoryRow extends StatelessWidget {
  final DayMark _mark;
  final String _title;
  final String _subtitle;
  final VoidCallback? _onTap;

  const new({
    super.key,
    required this._mark,
    required this._title,
    required this._subtitle,
    this._onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: _onTap != null,
      label: '$_title, $_subtitle',
      excludeSemantics: true,
      child: SereniaCard(
        radius: SereniaRadius.md,
        padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
        onTap: _onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            spacing: SereniaSpacing.gap,
            children: [
              DayBadge(_mark, size: 44, history: true),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _title,
                      style: const TextStyle(
                        color: SereniaColors.text,
                        fontSize: 16,
                        height: 22 / 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      _subtitle,
                      style: const TextStyle(
                        color: SereniaColors.neutro700,
                        fontSize: 14,
                        height: 20 / 14,
                      ),
                    ),
                  ],
                ),
              ),
              if (_onTap != null)
                const Icon(
                  Icons.chevron_right_rounded,
                  color: SereniaColors.primary,
                  size: 24,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
