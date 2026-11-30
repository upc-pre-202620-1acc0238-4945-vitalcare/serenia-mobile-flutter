import 'package:flutter/material.dart';
import 'package:serenia_app/core/serenia_colors.dart';
import 'package:serenia_app/core/serenia_dimens.dart';
import 'package:serenia_app/core/widgets/serenia_buttons.dart';

class MessageSectionHeader extends StatelessWidget {
  final String _title;
  final VoidCallback _onSeeAll;

  const new({super.key, required this._title, required this._onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: SereniaSpacing.xs),
      child: Row(
        spacing: SereniaSpacing.sm,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                _title,
                style: const TextStyle(
                  color: SereniaColors.text,
                  fontSize: 17,
                  height: 22 / 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          ActionLink(label: 'Ver todos', onPressed: _onSeeAll),
        ],
      ),
    );
  }
}
