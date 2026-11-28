import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:serenia_app/core/serenia_dimens.dart';
import 'package:serenia_app/core/widgets/load_error.dart';
import 'package:serenia_app/core/widgets/screen_header.dart';
import 'package:serenia_app/core/widgets/serenia_buttons.dart';
import 'package:serenia_app/core/widgets/serenia_snack_bar.dart';
import 'package:serenia_app/features/socialcompanionship/presentation/all_audios_page.dart';
import 'package:serenia_app/features/socialcompanionship/presentation/all_photos_page.dart';
import 'package:serenia_app/features/socialcompanionship/presentation/audio_message_list.dart';
import 'package:serenia_app/features/socialcompanionship/presentation/empty_messages_card.dart';
import 'package:serenia_app/features/socialcompanionship/presentation/message_photo_picker.dart';
import 'package:serenia_app/features/socialcompanionship/presentation/message_section_header.dart';
import 'package:serenia_app/features/socialcompanionship/presentation/messages_view_model.dart';
import 'package:serenia_app/features/socialcompanionship/presentation/photo_grid.dart';
import 'package:serenia_app/features/socialcompanionship/presentation/photos_hint.dart';
import 'package:serenia_app/features/socialcompanionship/presentation/photo_review_page.dart';
import 'package:serenia_app/features/socialcompanionship/presentation/photo_review_view_model.dart';

class MessagesPage extends StatelessWidget {
  final MessagesViewModel _viewModel;

  const new({super.key, required this._viewModel});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(value: _viewModel, child: const _MessagesView());
  }
}

class _MessagesView extends StatelessWidget {
  const new();

  static const int _previewCount = 3;

  Future<void> _openAllAudios(BuildContext context) {
    final MessagesViewModel viewModel = context.read<MessagesViewModel>();
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            BlocProvider.value(value: viewModel, child: const AllAudiosPage()),
      ),
    );
  }

  Future<void> _openAllPhotos(BuildContext context) {
    final MessagesViewModel viewModel = context.read<MessagesViewModel>();
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            BlocProvider.value(value: viewModel, child: const AllPhotosPage()),
      ),
    );
  }

  Future<void> _sendPhoto(BuildContext context) async {
    final MessagesViewModel viewModel = context.read<MessagesViewModel>();
    final MessagesState state = viewModel.state;
    if (state.circle == null) return;
    final Uint8List? photo;
    try {
      photo = await MessagePhotoPicker.pickFromGallery();
    } catch (_) {
      viewModel.showMessage(PhotoReviewViewModel.photoNotRead);
      return;
    }
    if (photo == null || !context.mounted) return;
    await viewModel.pause();
    if (!context.mounted) return;
    final PhotoReviewState? result = await Navigator.push<PhotoReviewState>(
      context,
      MaterialPageRoute(
        builder: (context) => PhotoReviewPage(
          careCircleId: state.circle!.careCircleId,
          olderAdultFirstName: state.olderAdultFirstName,
          photo: photo!,
        ),
      ),
    );
    if (result?.sent != null) {
      viewModel.photoSent(result!.sent!, result.photo);
    }
  }

  @override
  Widget build(BuildContext context) {
    final MessagesViewModel viewModel = context.read<MessagesViewModel>();

    return BlocConsumer<MessagesViewModel, MessagesState>(
      listenWhen: (previous, current) =>
          current.message != null && current.message != previous.message,
      listener: (context, state) {
        showSereniaSnackBar(context, state.message!);
        viewModel.clearMessage();
      },
      builder: (context, state) {
        return Scaffold(
          body: SafeArea(
            child: state.circle == null
                ? _withoutCircle(state, viewModel)
                : _content(context, state, viewModel),
          ),
        );
      },
    );
  }

  Widget _withoutCircle(MessagesState state, MessagesViewModel viewModel) {
    return ListView(
      padding: const EdgeInsets.all(SereniaSpacing.screen),
      children: [
        const ScreenHeader(title: 'Mensajes'),
        if (state.loadError != null)
          LoadError(message: state.loadError!, onRetry: viewModel.load)
        else
          const Padding(
            padding: EdgeInsets.all(SereniaSpacing.xl),
            child: Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }

  Widget _content(
    BuildContext context,
    MessagesState state,
    MessagesViewModel viewModel,
  ) {
    final String name = state.olderAdultFirstName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: viewModel.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                SereniaSpacing.screen,
                SereniaSpacing.screen,
                SereniaSpacing.screen,
                SereniaSpacing.sm,
              ),
              children: [
                ScreenHeader(title: 'Mensajes con $name'),
                const SizedBox(height: SereniaSpacing.tight),
                MessageSectionHeader(
                  title: 'Audios de $name',
                  onSeeAll: () => _openAllAudios(context),
                ),
                const SizedBox(height: SereniaSpacing.tight),
                if (state.audios.isEmpty)
                  NoAudiosCard(olderAdultFirstName: name)
                else
                  AudioMessageList(
                    audios: state.audios.take(_previewCount).toList(),
                    state: state,
                    onToggle: viewModel.toggle,
                  ),
                const SizedBox(height: SereniaSpacing.tight),
                MessageSectionHeader(
                  title: 'Fotos para $name',
                  onSeeAll: () => _openAllPhotos(context),
                ),
                const SizedBox(height: SereniaSpacing.tight),
                PhotosHint(olderAdultFirstName: name),
                const SizedBox(height: SereniaSpacing.tight),
                if (state.photos.isEmpty)
                  NoPhotosCard(olderAdultFirstName: name)
                else
                  PhotoGrid(
                    photos: state.photos.take(PhotoGrid.columns).toList(),
                    token: state.token,
                    isMine: state.isMine,
                    justSentPhotoId: state.justSentPhotoId,
                    localPhotos: state.sentPhotoBytes,
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            SereniaSpacing.screen,
            SereniaSpacing.sm,
            SereniaSpacing.screen,
            SereniaSpacing.gap,
          ),
          child: PrimaryButton(
            label: 'Enviarle una foto',
            icon: Icons.image_outlined,
            onPressed: () => _sendPhoto(context),
          ),
        ),
      ],
    );
  }
}
