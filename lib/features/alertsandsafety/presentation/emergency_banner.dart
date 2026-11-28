import 'package:flutter/material.dart';
import 'package:serenia_app/core/serenia_colors.dart';
import 'package:serenia_app/core/serenia_dimens.dart';
import 'package:serenia_app/core/widgets/serenia_buttons.dart';
import 'package:serenia_app/features/alertsandsafety/presentation/alert_date_format.dart';

class EmergencyBanner extends StatelessWidget {
  final String _olderAdultFirstName;
  final DateTime _at;
  final List<String> _alsoNotified;
  final String? _owner;
  final VoidCallback? _onCall;
  final VoidCallback? _onTakeIt;

  const new({
    super.key,
    required this._olderAdultFirstName,
    required this._at,
    this._alsoNotified = const [],
    this._owner,
    this._onCall,
    this._onTakeIt,
  });

  static const List<String> _weekdays = [
    'lunes',
    'martes',
    'miércoles',
    'jueves',
    'viernes',
    'sábado',
    'domingo',
  ];

  static String when(DateTime at, DateTime now) {
    final DateTime today = DateTime.utc(now.year, now.month, now.day);
    final DateTime day = DateTime.utc(at.year, at.month, at.day);
    final int daysAgo = today.difference(day).inDays;
    final String time = AlertDateFormat.time(at);
    if (daysAgo == 0) return 'Hoy a las $time';
    if (daysAgo == 1) return 'Ayer a las $time';
    return 'El ${_weekdays[at.weekday - 1]} ${at.day} a las $time';
  }

  String get _subtitle {
    final String at = when(_at, DateTime.now());
    if (_alsoNotified.isEmpty) return at;
    final String names = _alsoNotified.length == 1
        ? _alsoNotified.first
        : '${_alsoNotified.sublist(0, _alsoNotified.length - 1).join(', ')} '
              'y ${_alsoNotified.last}';
    return '$at · También avisamos a $names';
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(SereniaSpacing.md),
        decoration: BoxDecoration(
          color: SereniaColors.errorBg,
          border: Border.all(color: SereniaColors.error, width: 2),
          borderRadius: BorderRadius.circular(SereniaRadius.lg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: SereniaSpacing.gap,
          children: [
            Row(
              spacing: SereniaSpacing.gap,
              children: [
                Container(
                  width: SereniaSizes.avatar,
                  height: SereniaSizes.avatar,
                  decoration: const BoxDecoration(
                    color: SereniaColors.error,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.notifications_active_outlined,
                    color: SereniaColors.neutro50,
                    size: 26,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          '$_olderAdultFirstName pidió ayuda',
                          style: const TextStyle(
                            color: SereniaColors.neutro900,
                            fontSize: 20,
                            height: 26 / 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        _subtitle,
                        style: const TextStyle(
                          color: SereniaColors.neutro800,
                          fontSize: 15,
                          height: 20 / 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (_onCall != null)
              EmergencyButton(
                label: 'Llamar a $_olderAdultFirstName ahora',
                onPressed: _onCall,
              ),
            if (_owner != null)
              Text(
                _owner,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: SereniaColors.teal800,
                  fontSize: 15,
                  height: 20 / 15,
                  fontWeight: FontWeight.w700,
                ),
              )
            else
              StrongOutlineButton(label: 'Yo me encargo', onPressed: _onTakeIt),
          ],
        ),
      ),
    );
  }
}
