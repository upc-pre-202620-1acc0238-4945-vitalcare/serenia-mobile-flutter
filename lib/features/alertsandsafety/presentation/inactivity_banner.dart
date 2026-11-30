import 'package:flutter/material.dart';
import 'package:serenia_app/core/serenia_colors.dart';
import 'package:serenia_app/core/serenia_dimens.dart';
import 'package:serenia_app/core/widgets/serenia_buttons.dart';

class InactivityBanner extends StatelessWidget {
  final String _olderAdultFirstName;
  final String _body;
  final String? _owner;
  final VoidCallback? _onCall;
  final VoidCallback? _onTakeIt;

  const new({
    super.key,
    required this._olderAdultFirstName,
    required this._body,
    this._owner,
    this._onCall,
    this._onTakeIt,
  });

  @override
  Widget build(BuildContext context) {
    final List<Widget> actions = [
      if (_onCall != null)
        PrimaryButton(
          label: 'Llamar',
          icon: Icons.phone_rounded,
          onPressed: _onCall,
        ),
      if (_owner == null)
        SecondaryButton(label: 'Yo me encargo', onPressed: _onTakeIt),
    ];
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(SereniaSpacing.md),
        decoration: BoxDecoration(
          color: SereniaColors.warningBg,
          borderRadius: BorderRadius.circular(SereniaRadius.lg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: SereniaSpacing.gap,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: SereniaSpacing.gap,
              children: [
                Container(
                  width: SereniaSizes.avatarSmall,
                  height: SereniaSizes.avatarSmall,
                  decoration: const BoxDecoration(
                    color: SereniaColors.warningIconBg,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.schedule_rounded,
                    color: SereniaColors.warningText,
                    size: 22,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: SereniaSpacing.xxs,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          '$_olderAdultFirstName aún no responde hoy',
                          style: const TextStyle(
                            color: SereniaColors.warningText,
                            fontSize: 17,
                            height: 24 / 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        _body,
                        style: const TextStyle(
                          color: SereniaColors.neutro800,
                          fontSize: 15,
                          height: 22 / 15,
                        ),
                      ),
                      if (_owner != null)
                        Text(
                          _owner,
                          style: const TextStyle(
                            color: SereniaColors.teal800,
                            fontSize: 15,
                            height: 22 / 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (actions.isNotEmpty)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: SereniaSpacing.tight,
                children: [
                  for (final Widget action in actions) Expanded(child: action),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
