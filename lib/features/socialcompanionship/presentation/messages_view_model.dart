import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:serenia_app/core/error_messages.dart';
import 'package:serenia_app/core/session_storage.dart';
import 'package:serenia_app/features/carecircle/application/get_my_circle_use_case.dart';
import 'package:serenia_app/features/carecircle/domain/my_circle.dart';
import 'package:serenia_app/features/socialcompanionship/application/get_audio_file_use_case.dart';
import 'package:serenia_app/features/socialcompanionship/application/get_audio_messages_use_case.dart';
import 'package:serenia_app/features/socialcompanionship/application/get_photo_messages_use_case.dart';
import 'package:serenia_app/features/socialcompanionship/application/mark_audio_message_played_use_case.dart';
import 'package:serenia_app/features/socialcompanionship/domain/audio_message.dart';
import 'package:serenia_app/features/socialcompanionship/domain/photo_message.dart';
import 'package:serenia_app/features/socialcompanionship/domain/voice_message_player.dart';

class MessagesState {
  final bool loading;
  final String? loadError;
  final MyCircle? circle;
  final String? token;
  final List<AudioMessage> audios;
  final List<PhotoMessage> photos;
  final String? currentAudioId;
  final bool preparing;
  final bool playing;
  final Duration position;
  final Duration? currentDuration;
  final String? justSentPhotoId;
  final Map<String, Uint8List> sentPhotoBytes;
  final String? message;

  const new({
    this.loading = true,
    this.loadError,
    this.circle,
    this.token,
    this.audios = const [],
    this.photos = const [],
    this.currentAudioId,
    this.preparing = false,
    this.playing = false,
    this.position = Duration.zero,
    this.currentDuration,
    this.justSentPhotoId,
    this.sentPhotoBytes = const {},
    this.message,
  });

  String get olderAdultFirstName => circle?.olderAdultFirstName ?? '';

  bool isCurrent(AudioMessage audio) => currentAudioId == audio.id;

  bool isMine(PhotoMessage photo) => photo.senderId == circle?.myUserId;

  MessagesState copyWith({
    bool? loading,
    String? Function()? loadError,
    MyCircle? circle,
    String? token,
    List<AudioMessage>? audios,
    List<PhotoMessage>? photos,
    String? Function()? currentAudioId,
    bool? preparing,
    bool? playing,
    Duration? position,
    Duration? Function()? currentDuration,
    String? Function()? justSentPhotoId,
    Map<String, Uint8List>? sentPhotoBytes,
    String? Function()? message,
  }) {
    return MessagesState(
      loading: loading ?? this.loading,
      loadError: loadError == null ? this.loadError : loadError(),
      circle: circle ?? this.circle,
      token: token ?? this.token,
      audios: audios ?? this.audios,
      photos: photos ?? this.photos,
      currentAudioId: currentAudioId == null
          ? this.currentAudioId
          : currentAudioId(),
      preparing: preparing ?? this.preparing,
      playing: playing ?? this.playing,
      position: position ?? this.position,
      currentDuration: currentDuration == null
          ? this.currentDuration
          : currentDuration(),
      justSentPhotoId: justSentPhotoId == null
          ? this.justSentPhotoId
          : justSentPhotoId(),
      sentPhotoBytes: sentPhotoBytes ?? this.sentPhotoBytes,
      message: message == null ? this.message : message(),
    );
  }
}

class MessagesViewModel extends Cubit<MessagesState> {
  final GetMyCircleUseCase _getMyCircle;
  final GetAudioMessagesUseCase _getAudioMessages;
  final GetPhotoMessagesUseCase _getPhotoMessages;
  final GetAudioFileUseCase _getAudioFile;
  final MarkAudioMessagePlayedUseCase _markAudioMessagePlayed;
  final VoiceMessagePlayer _player;
  final SessionStorage _storage;

  late final List<StreamSubscription<Object?>> _subscriptions;

  new({
    required this._getMyCircle,
    required this._getAudioMessages,
    required this._getPhotoMessages,
    required this._getAudioFile,
    required this._markAudioMessagePlayed,
    required this._player,
    required this._storage,
  }) : super(const MessagesState()) {
    _subscriptions = [
      _player.positions.listen(_onPosition),
      _player.playingChanges.listen(_onPlayingChanged),
      _player.completions.listen((_) => _onCompleted()),
    ];
  }

  static const String noLink = 'Aún no tienes un familiar vinculado.';
  static const String playFailed =
      'No pudimos reproducir este audio. Intenta de nuevo.';

  Future<void> load() async {
    if (state.circle == null) {
      emit(state.copyWith(loading: true, loadError: () => null));
    }
    try {
      final MyCircle? circle = await _getMyCircle.execute();
      if (circle == null) {
        emit(state.copyWith(loading: false, loadError: () => noLink));
        return;
      }
      final Future<List<PhotoMessage>> loadingPhotos = _getPhotoMessages
          .execute(circle.careCircleId);
      final List<AudioMessage> audios = await _getAudioMessages.execute(
        circle.careCircleId,
      );
      final List<PhotoMessage> photos = await loadingPhotos;
      final String? token = await _storage.getToken();
      emit(
        state.copyWith(
          loading: false,
          loadError: () => null,
          circle: circle,
          token: token,
          audios: _keepPlayed(audios),
          photos: photos,
          justSentPhotoId: () => null,
        ),
      );
    } catch (e) {
      if (state.circle == null) {
        emit(
          state.copyWith(
            loading: false,
            loadError: () => ErrorMessages.from(e),
          ),
        );
      } else {
        emit(state.copyWith(message: () => ErrorMessages.from(e)));
      }
    }
  }

  List<AudioMessage> _keepPlayed(List<AudioMessage> audios) {
    final Set<String> played = {
      for (final AudioMessage audio in state.audios)
        if (audio.played) audio.id,
    };
    return [
      for (final AudioMessage audio in audios)
        played.contains(audio.id) ? audio.markAsPlayed() : audio,
    ];
  }

  Future<void> toggle(AudioMessage audio) async {
    if (state.isCurrent(audio)) {
      if (state.preparing) return;
      state.playing ? await _player.pause() : await _player.play();
      return;
    }
    await _player.stop();
    emit(
      state.copyWith(
        currentAudioId: () => audio.id,
        preparing: true,
        playing: false,
        position: Duration.zero,
        currentDuration: () => audio.duration,
      ),
    );
    try {
      final Uint8List bytes = await _getAudioFile.execute(audio);
      if (isClosed || !state.isCurrent(audio)) return;
      final Duration? duration = await _player.open(audio.id, bytes);
      if (isClosed || !state.isCurrent(audio)) return;
      emit(
        state.copyWith(
          preparing: false,
          currentDuration: () => duration ?? audio.duration,
        ),
      );
      await _player.play();
      _markAsPlayed(audio);
    } catch (_) {
      if (isClosed || !state.isCurrent(audio)) return;
      emit(
        state.copyWith(
          currentAudioId: () => null,
          preparing: false,
          playing: false,
          position: Duration.zero,
          message: () => playFailed,
        ),
      );
    }
  }

  Future<void> pause() async {
    if (state.preparing) {
      emit(
        state.copyWith(
          currentAudioId: () => null,
          preparing: false,
          position: Duration.zero,
          currentDuration: () => null,
        ),
      );
      return;
    }
    if (state.playing) await _player.pause();
  }

  void _markAsPlayed(AudioMessage audio) {
    if (audio.played) return;
    emit(
      state.copyWith(
        audios: [
          for (final AudioMessage item in state.audios)
            item.id == audio.id ? item.markAsPlayed() : item,
        ],
      ),
    );
    _markAudioMessagePlayed.execute(audio).ignore();
  }

  void _onPosition(Duration position) {
    if (isClosed || state.currentAudioId == null || state.preparing) return;
    emit(state.copyWith(position: position));
  }

  void _onPlayingChanged(bool playing) {
    if (isClosed || state.currentAudioId == null) return;
    emit(state.copyWith(playing: playing));
  }

  void _onCompleted() {
    if (isClosed) return;
    emit(
      state.copyWith(
        currentAudioId: () => null,
        playing: false,
        position: Duration.zero,
        currentDuration: () => null,
      ),
    );
    _player.stop();
  }

  void photoSent(PhotoMessage photo, Uint8List bytes) {
    emit(
      state.copyWith(
        photos: [
          photo,
          for (final PhotoMessage item in state.photos)
            if (item.id != photo.id) item,
        ],
        justSentPhotoId: () => photo.id,
        sentPhotoBytes: {...state.sentPhotoBytes, photo.id: bytes},
        message: () =>
            'Foto enviada. ${state.olderAdultFirstName} ya puede verla.',
      ),
    );
  }

  void showMessage(String message) {
    emit(state.copyWith(message: () => message));
  }

  void clearMessage() {
    emit(state.copyWith(message: () => null));
  }

  @override
  Future<void> close() async {
    for (final StreamSubscription<Object?> subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _player.dispose();
    return super.close();
  }
}
