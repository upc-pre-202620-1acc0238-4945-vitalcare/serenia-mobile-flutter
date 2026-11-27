import 'package:flutter/material.dart';
import 'package:serenia_app/features/socialcompanionship/domain/audio_message.dart';
import 'package:serenia_app/features/socialcompanionship/presentation/audio_tile.dart';
import 'package:serenia_app/features/socialcompanionship/presentation/messages_view_model.dart';

class AudioMessageList extends StatelessWidget {
  final List<AudioMessage> _audios;
  final MessagesState _state;
  final ValueChanged<AudioMessage> _onToggle;

  const new({
    super.key,
    required this._audios,
    required this._state,
    required this._onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        for (final AudioMessage audio in _audios)
          AudioTile(
            key: ValueKey(audio.id),
            audio: audio,
            senderFirstName: _state.olderAdultFirstName,
            current: _state.isCurrent(audio),
            preparing: _state.isCurrent(audio) && _state.preparing,
            playing: _state.isCurrent(audio) && _state.playing,
            position: _state.isCurrent(audio) ? _state.position : Duration.zero,
            duration: _state.isCurrent(audio) ? _state.currentDuration : null,
            onToggle: () => _onToggle(audio),
          ),
      ],
    );
  }
}
