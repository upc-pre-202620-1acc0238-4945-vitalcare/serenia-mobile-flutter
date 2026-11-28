import 'package:flutter/material.dart';
import 'package:serenia_app/core/serenia_colors.dart';
import 'package:serenia_app/core/serenia_dimens.dart';
import 'package:serenia_app/core/widgets/serenia_buttons.dart';
import 'package:serenia_app/features/dailycheckin/presentation/day_mark.dart';
import 'package:serenia_app/features/dailycheckin/presentation/mood_face.dart';

class CheckInStatusCard extends StatelessWidget {
  final String _overline;
  final DayMark _mark;
  final String _title;
  final String _body;
  final String? _question;
  final VoidCallback? _onHistory;

  const new({
    super.key,
    required this._overline,
    required this._mark,
    required this._title,
    required this._body,
    this._question,
    this._onHistory,
  });

  static const TextStyle _text = TextStyle(
    color: SereniaColors.neutro700,
    fontSize: 15,
    height: 22 / 15,
  );

  @override
  Widget build(BuildContext context) {
    final bool answered = _mark.mood != null;
    return Container(
      padding: EdgeInsets.fromLTRB(18, 18, 18, _onHistory == null ? 18 : 6),
      decoration: BoxDecoration(
        color: _mark.cardBackground,
        border: Border.all(color: _mark.cardBorder, width: 2),
        borderRadius: BorderRadius.circular(SereniaRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: SereniaSpacing.tight,
        children: [
          Text(
            _overline.toUpperCase(),
            style: const TextStyle(
              color: SereniaColors.neutro700,
              fontSize: 13,
              height: 16 / 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.78,
            ),
          ),
          Row(
            spacing: SereniaSpacing.cardInset,
            children: [
              DayBadge(_mark),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        _title,
                        style: TextStyle(
                          color: SereniaColors.text,
                          fontSize: answered ? 24 : 22,
                          height: answered ? 30 / 24 : 28 / 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(_body, style: _text),
                  ],
                ),
              ),
            ],
          ),
          if (_question != null && _question.isNotEmpty)
            Text('Pregunta del día: «$_question»', style: _text),
          if (_onHistory != null)
            ActionLink(
              label: 'Ver historial',
              onPressed: _onHistory,
              showChevron: true,
            ),
        ],
      ),
    );
  }
}
