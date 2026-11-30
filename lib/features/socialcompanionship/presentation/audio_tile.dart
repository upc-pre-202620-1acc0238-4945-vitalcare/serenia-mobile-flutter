import 'package:flutter/material.dart';
import 'package:serenia_app/core/serenia_colors.dart';
import 'package:serenia_app/core/serenia_dimens.dart';
import 'package:serenia_app/core/widgets/serenia_card.dart';
import 'package:serenia_app/features/socialcompanionship/domain/audio_message.dart';
import 'package:serenia_app/features/socialcompanionship/presentation/message_date_format.dart';

class AudioTile extends StatelessWidget {
  final AudioMessage _audio;
  final String _senderFirstName;
  final bool _current;
  final bool _preparing;
  final bool _playing;
  final Duration _position;
  final Duration? _duration;
  final VoidCallback _onToggle;

  const new({
    super.key,
    required this._audio,
    required this._senderFirstName,
    this._current = false,
    this._preparing = false,
    this._playing = false,
    this._position = Duration.zero,
    this._duration,
    required this._onToggle,
  });

  static const double _buttonSize = 52;

  Duration get _length => _duration ?? _audio.duration;

  double get _progress {
    if (!_current || _length.inMilliseconds == 0) return 0;
    return _position.inMilliseconds / _length.inMilliseconds;
  }

  String get _time {
    final String length = MessageDateFormat.clock(_length);
    if (!_current || _preparing) return length;
    return '${MessageDateFormat.clock(_position)} / $length';
  }

  @override
  Widget build(BuildContext context) {
    final String when = MessageDateFormat.audioWhen(
      _audio.sentAt,
      DateTime.now(),
    );
    final String action = _current && _playing ? 'Pausar' : 'Escuchar';
    const TextStyle meta = TextStyle(
      color: SereniaColors.neutro700,
      fontSize: 13,
      height: 18 / 13,
    );

    return SereniaCard(
      color: _current ? SereniaColors.durazno100 : SereniaColors.surface,
      radius: SereniaRadius.md,
      padding: const EdgeInsets.symmetric(
        horizontal: SereniaSpacing.cardInset,
        vertical: SereniaSpacing.gap,
      ),
      child: Row(
        spacing: SereniaSpacing.gap,
        children: [
          Semantics(
            button: true,
            label: '$action audio de $_senderFirstName de $when',
            excludeSemantics: true,
            child: Material(
              color: SereniaColors.primary,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: _onToggle,
                child: SizedBox.square(
                  dimension: _buttonSize,
                  child: Center(child: _buttonIcon()),
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                Row(
                  spacing: SereniaSpacing.sm,
                  children: [
                    Flexible(
                      child: Text(
                        'Audio de $_senderFirstName',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: SereniaColors.text,
                          fontSize: 16,
                          height: 22 / 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (!_audio.played) const _NewBadge(),
                  ],
                ),
                ExcludeSemantics(child: _ProgressBar(_progress)),
                Row(
                  spacing: SereniaSpacing.sm,
                  children: [
                    Expanded(child: Text(when, style: meta)),
                    Text(_time, style: meta),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buttonIcon() {
    if (_current && _preparing) {
      return const SizedBox.square(
        dimension: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: SereniaColors.onPrimary,
        ),
      );
    }
    return Icon(
      _current && _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
      color: SereniaColors.onPrimary,
      size: 28,
    );
  }
}

class _NewBadge extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SereniaColors.durazno800,
        borderRadius: BorderRadius.circular(SereniaRadius.pill),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          'Nuevo',
          style: TextStyle(
            color: SereniaColors.neutro50,
            fontSize: 12,
            height: 16 / 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final double _fraction;

  const new(this._fraction);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(SereniaRadius.pill),
      child: SizedBox(
        height: 6,
        child: Stack(
          children: [
            const Positioned.fill(
              child: ColoredBox(color: SereniaColors.neutro200),
            ),
            Positioned.fill(
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: _fraction.clamp(0.0, 1.0),
                child: const ColoredBox(color: SereniaColors.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
