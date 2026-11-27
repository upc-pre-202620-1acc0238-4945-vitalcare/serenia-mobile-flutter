import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:serenia_app/core/error_messages.dart';
import 'package:serenia_app/features/socialcompanionship/application/send_photo_message_use_case.dart';
import 'package:serenia_app/features/socialcompanionship/domain/photo_message.dart';
import 'package:serenia_app/features/socialcompanionship/domain/photo_not_supported_exception.dart';
import 'package:serenia_app/features/socialcompanionship/domain/photo_too_large_exception.dart';

class PhotoReviewState {
  final Uint8List photo;
  final bool sending;
  final String? error;
  final PhotoMessage? sent;

  const new({required this.photo, this.sending = false, this.error, this.sent});

  PhotoReviewState copyWith({
    Uint8List? photo,
    bool? sending,
    String? Function()? error,
    PhotoMessage? sent,
  }) {
    return PhotoReviewState(
      photo: photo ?? this.photo,
      sending: sending ?? this.sending,
      error: error == null ? this.error : error(),
      sent: sent ?? this.sent,
    );
  }
}

class PhotoReviewViewModel extends Cubit<PhotoReviewState> {
  final SendPhotoMessageUseCase _sendPhotoMessage;
  final String _careCircleId;

  new({
    required this._sendPhotoMessage,
    required this._careCircleId,
    required Uint8List photo,
  }) : super(PhotoReviewState(photo: photo));

  static const String photoNotRead = 'No pudimos abrir esa foto. Elige otra.';
  static const String photoTooLarge =
      'Esa foto pesa mucho. Elige otra más liviana.';

  void changePhoto(Uint8List photo) {
    if (state.sending) return;
    emit(state.copyWith(photo: photo, error: () => null));
  }

  void photoNotAvailable() {
    emit(state.copyWith(error: () => photoNotRead));
  }

  Future<void> send() async {
    if (state.sending) return;
    emit(state.copyWith(sending: true, error: () => null));
    try {
      final PhotoMessage sent = await _sendPhotoMessage.execute(
        _careCircleId,
        state.photo,
      );
      emit(state.copyWith(sending: false, sent: sent));
    } on PhotoNotSupportedException {
      emit(state.copyWith(sending: false, error: () => photoNotRead));
    } on PhotoTooLargeException {
      emit(state.copyWith(sending: false, error: () => photoTooLarge));
    } catch (e) {
      emit(state.copyWith(sending: false, error: () => ErrorMessages.from(e)));
    }
  }
}
