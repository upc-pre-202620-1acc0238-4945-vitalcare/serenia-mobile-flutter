import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:serenia_app/core/authorized_image.dart';
import 'package:serenia_app/core/serenia_colors.dart';
import 'package:serenia_app/core/serenia_dimens.dart';
import 'package:serenia_app/features/socialcompanionship/domain/photo_message.dart';
import 'package:serenia_app/features/socialcompanionship/presentation/message_date_format.dart';

class PhotoGrid extends StatelessWidget {
  final List<PhotoMessage> _photos;
  final String? _token;
  final bool Function(PhotoMessage photo) _isMine;
  final String? _justSentPhotoId;
  final Map<String, Uint8List> _localPhotos;

  const new({
    super.key,
    required this._photos,
    required this._token,
    required this._isMine,
    this._justSentPhotoId,
    this._localPhotos = const {},
  });

  static const int columns = 3;
  static const double _spacing = 8;

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    final List<Widget> rows = [];
    for (int start = 0; start < _photos.length; start += columns) {
      final List<PhotoMessage> row = _photos.skip(start).take(columns).toList();
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: _spacing,
          children: [
            for (final PhotoMessage photo in row)
              Expanded(child: _tile(photo, now)),
            for (int i = row.length; i < columns; i++) const Spacer(),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _spacing,
      children: rows,
    );
  }

  Widget _tile(PhotoMessage photo, DateTime now) {
    final bool justSent = photo.id == _justSentPhotoId;
    final String author = _isMine(photo) ? 'Tú' : 'Un familiar';
    final String when = justSent
        ? 'ahora'
        : MessageDateFormat.photoWhen(photo.sentAt, now);
    return _PhotoTile(
      image: _imageOf(photo),
      caption: '$author · $when',
      justSent: justSent,
    );
  }

  ImageProvider? _imageOf(PhotoMessage photo) {
    final Uint8List? bytes = _localPhotos[photo.id];
    if (bytes != null) return MemoryImage(bytes);
    return AuthorizedImage.provider(photo.mediaUrl, _token);
  }
}

class _PhotoTile extends StatelessWidget {
  final ImageProvider? _image;
  final String _caption;
  final bool _justSent;

  const new({
    required this._image,
    required this._caption,
    required this._justSent,
  });

  static const double _height = 96;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'Foto, $_caption',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: SereniaSpacing.xs,
        children: [
          SizedBox(
            height: _height,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(SereniaRadius.sm),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const ColoredBox(
                    color: SereniaColors.teal50,
                    child: Icon(
                      Icons.image_outlined,
                      color: SereniaColors.neutro600,
                      size: 24,
                    ),
                  ),
                  if (_image != null)
                    Image(
                      image: _image,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const SizedBox.shrink(),
                    ),
                  if (_justSent)
                    const Positioned(left: 6, top: 6, child: _NowBadge()),
                ],
              ),
            ),
          ),
          Text(
            _caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: SereniaColors.neutro700,
              fontSize: 13,
              height: 18 / 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _NowBadge extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SereniaColors.teal800,
        borderRadius: BorderRadius.circular(SereniaRadius.pill),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 1),
        child: Text(
          'Ahora',
          style: TextStyle(
            color: SereniaColors.neutro50,
            fontSize: 11,
            height: 16 / 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
