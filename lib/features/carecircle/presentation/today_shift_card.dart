import 'package:flutter/material.dart';
import 'package:serenia_app/core/serenia_colors.dart';
import 'package:serenia_app/core/serenia_dimens.dart';
import 'package:serenia_app/core/widgets/serenia_card.dart';

class TodayShiftCard extends StatelessWidget {
  final String _title;
  final String _subtitle;
  final VoidCallback? _onTap;

  const new({
    super.key,
    required this._title,
    required this._subtitle,
    this._onTap,
  });

  factory TodayShiftCard.forToday({
    Key? key,
    required bool isMine,
    String? assigneeFirstName,
    VoidCallback? onTap,
  }) {
    if (isMine) {
      return TodayShiftCard(
        key: key,
        title: 'Te toca a ti',
        subtitle: 'Una llamada o un mensaje cuentan.',
        onTap: onTap,
      );
    }
    if (assigneeFirstName == null) {
      return TodayShiftCard(
        key: key,
        title: 'Nadie se anotó hoy',
        subtitle: '¿Te anotas? Una llamada o un mensaje cuentan.',
        onTap: onTap,
      );
    }
    return TodayShiftCard(
      key: key,
      title: 'Acompaña $assigneeFirstName',
      subtitle: 'Hoy no te toca, pero puedes escribirle igual.',
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: _onTap != null,
      label: 'Turno de hoy. $_title. $_subtitle',
      excludeSemantics: true,
      child: SereniaCard(
        onTap: _onTap,
        padding: const EdgeInsets.symmetric(
          horizontal: SereniaSpacing.cardInset,
          vertical: SereniaSpacing.gap,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            spacing: SereniaSpacing.cardInset,
            children: [
              Container(
                width: SereniaSizes.cardIcon,
                height: SereniaSizes.cardIcon,
                decoration: const BoxDecoration(
                  color: SereniaColors.teal100,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.calendar_today_outlined,
                  color: SereniaColors.teal800,
                  size: 22,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TURNO DE HOY',
                      style: TextStyle(
                        color: SereniaColors.neutro700,
                        fontSize: 13,
                        height: 16 / 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.78,
                      ),
                    ),
                    Text(
                      _title,
                      style: const TextStyle(
                        color: SereniaColors.text,
                        fontSize: 18,
                        height: 24 / 18,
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
