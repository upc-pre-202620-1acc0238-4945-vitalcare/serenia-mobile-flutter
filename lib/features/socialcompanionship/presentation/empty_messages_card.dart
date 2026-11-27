import 'package:flutter/material.dart';
import 'package:serenia_app/core/serenia_colors.dart';
import 'package:serenia_app/core/serenia_dimens.dart';
import 'package:serenia_app/core/widgets/dashed_border.dart';

class EmptyMessagesCard extends StatelessWidget {
  final IconData _icon;
  final String _title;
  final String _body;

  const new({
    super.key,
    required this._icon,
    required this._title,
    required this._body,
  });

  @override
  Widget build(BuildContext context) {
    return DashedBorder(
      color: SereniaColors.neutro300,
      radius: SereniaRadius.md,
      dash: 7,
      gap: 5,
      child: Container(
        padding: const EdgeInsets.all(SereniaSpacing.md),
        decoration: BoxDecoration(
          color: SereniaColors.surface,
          borderRadius: BorderRadius.circular(SereniaRadius.md),
        ),
        child: Row(
          spacing: SereniaSpacing.gap,
          children: [
            Container(
              width: SereniaSizes.cardIcon,
              height: SereniaSizes.cardIcon,
              decoration: const BoxDecoration(
                color: SereniaColors.durazno200,
                shape: BoxShape.circle,
              ),
              child: Icon(_icon, color: SereniaColors.durazno900, size: 24),
            ),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: _title,
                      style: const TextStyle(
                        color: SereniaColors.text,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    TextSpan(text: ' $_body'),
                  ],
                ),
                style: const TextStyle(
                  color: SereniaColors.neutro700,
                  fontSize: 15,
                  height: 22 / 15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NoAudiosCard extends StatelessWidget {
  final String _olderAdultFirstName;

  const new({super.key, required this._olderAdultFirstName});

  @override
  Widget build(BuildContext context) {
    return EmptyMessagesCard(
      icon: Icons.mic_none_rounded,
      title: '$_olderAdultFirstName aún no ha enviado audios.',
      body: 'Cuando use «Cuéntame algo» en su app, los escucharás aquí.',
    );
  }
}

class NoPhotosCard extends StatelessWidget {
  final String _olderAdultFirstName;

  const new({super.key, required this._olderAdultFirstName});

  @override
  Widget build(BuildContext context) {
    return EmptyMessagesCard(
      icon: Icons.image_outlined,
      title: 'Aún no le has enviado fotos.',
      body:
          'Elige una de tu galería y $_olderAdultFirstName la verá en su app.',
    );
  }
}
