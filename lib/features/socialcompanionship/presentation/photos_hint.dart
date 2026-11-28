import 'package:flutter/material.dart';
import 'package:serenia_app/core/serenia_colors.dart';

class PhotosHint extends StatelessWidget {
  final String _olderAdultFirstName;

  const new({super.key, required this._olderAdultFirstName});

  @override
  Widget build(BuildContext context) {
    return Text(
      '$_olderAdultFirstName las ve en su app, en Familia › Fotos.',
      style: const TextStyle(
        color: SereniaColors.neutro700,
        fontSize: 14,
        height: 20 / 14,
      ),
    );
  }
}
