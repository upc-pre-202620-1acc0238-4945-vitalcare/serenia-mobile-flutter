import 'package:flutter/material.dart';
import 'package:serenia_app/core/serenia_colors.dart';
import 'package:serenia_app/core/serenia_dimens.dart';
import 'package:serenia_app/core/widgets/serenia_buttons.dart';

class SuggestionCard extends StatelessWidget {
  final String _olderAdultFirstName;
  final String _text;
  final VoidCallback? _onCall;
  final VoidCallback? _onDismiss;

  const new({
    super.key,
    required this._olderAdultFirstName,
    required this._text,
    this._onCall,
    this._onDismiss,
  });

  factory SuggestionCard.forStreak({
    Key? key,
    required String olderAdultFirstName,
    required int consecutiveDays,
    VoidCallback? onCall,
    VoidCallback? onDismiss,
  }) {
    final String days = consecutiveDays == 1
        ? '1 día'
        : '$consecutiveDays días seguidos';
    return SuggestionCard(
      key: key,
      olderAdultFirstName: olderAdultFirstName,
      text:
          '$olderAdultFirstName se sintió «no tan bien» $days. '
          '¿Le acompañas hoy?',
      onCall: onCall,
      onDismiss: onDismiss,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(SereniaSpacing.md),
      decoration: BoxDecoration(
        color: SereniaColors.durazno100,
        border: Border.all(color: SereniaColors.durazno300, width: 2),
        borderRadius: BorderRadius.circular(SereniaRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: SereniaSpacing.tight,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: SereniaSpacing.gap,
            children: [
              Container(
                width: SereniaSizes.avatarSmall,
                height: SereniaSizes.avatarSmall,
                decoration: const BoxDecoration(
                  color: SereniaColors.durazno200,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lightbulb_outline_rounded,
                  color: SereniaColors.durazno900,
                  size: 22,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: SereniaSpacing.xxs,
                  children: [
                    const Text(
                      'SUGERENCIA',
                      style: TextStyle(
                        color: SereniaColors.durazno800,
                        fontSize: 13,
                        height: 16 / 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.78,
                      ),
                    ),
                    Semantics(
                      header: true,
                      child: Text(
                        _text,
                        style: const TextStyle(
                          color: SereniaColors.text,
                          fontSize: 17,
                          height: 24 / 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: SereniaSpacing.tight,
            children: [
              if (_onCall != null)
                Expanded(
                  child: PrimaryButton(
                    label: 'Llamar a $_olderAdultFirstName',
                    icon: Icons.phone_rounded,
                    onPressed: _onCall,
                  ),
                ),
              DiscreetLink(label: 'Descartar', onPressed: _onDismiss),
            ],
          ),
        ],
      ),
    );
  }
}
