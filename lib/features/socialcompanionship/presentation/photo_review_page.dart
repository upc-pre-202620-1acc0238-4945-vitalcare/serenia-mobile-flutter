import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:serenia_app/core/serenia_colors.dart';
import 'package:serenia_app/core/serenia_dimens.dart';
import 'package:serenia_app/core/service_locator.dart';
import 'package:serenia_app/core/widgets/alert_banner.dart';
import 'package:serenia_app/core/widgets/back_link.dart';
import 'package:serenia_app/core/widgets/screen_header.dart';
import 'package:serenia_app/core/widgets/serenia_buttons.dart';
import 'package:serenia_app/features/socialcompanionship/presentation/message_photo_picker.dart';
import 'package:serenia_app/features/socialcompanionship/presentation/photo_review_view_model.dart';

class PhotoReviewPage extends StatelessWidget {
  final String _careCircleId;
  final String _olderAdultFirstName;
  final Uint8List _photo;

  const new({
    super.key,
    required this._careCircleId,
    required this._olderAdultFirstName,
    required this._photo,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          getIt<PhotoReviewViewModel>(param1: _careCircleId, param2: _photo),
      child: _PhotoReviewView(olderAdultFirstName: _olderAdultFirstName),
    );
  }
}

class _PhotoReviewView extends StatelessWidget {
  final String _olderAdultFirstName;

  const new({required this._olderAdultFirstName});

  static const double _previewHeight = 360;

  Future<void> _pickAnother(BuildContext context) async {
    final PhotoReviewViewModel viewModel = context.read<PhotoReviewViewModel>();
    try {
      final Uint8List? photo = await MessagePhotoPicker.pickFromGallery();
      if (photo != null) viewModel.changePhoto(photo);
    } catch (_) {
      viewModel.photoNotAvailable();
    }
  }

  @override
  Widget build(BuildContext context) {
    final PhotoReviewViewModel viewModel = context.read<PhotoReviewViewModel>();

    return BlocConsumer<PhotoReviewViewModel, PhotoReviewState>(
      listenWhen: (previous, current) => current.sent != previous.sent,
      listener: (context, state) {
        if (state.sent != null) Navigator.pop(context, state);
      },
      builder: (context, state) {
        return PopScope(
          canPop: !state.sending,
          child: Scaffold(
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  SereniaSpacing.screen,
                  SereniaSpacing.sm,
                  SereniaSpacing.screen,
                  SereniaSpacing.cardInset,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: ListView(
                        children: [
                          const BackLink(parent: 'Mensajes'),
                          const SizedBox(height: SereniaSpacing.gap),
                          const ScreenHeader(title: '¿Le envías esta foto?'),
                          const SizedBox(height: SereniaSpacing.gap),
                          Semantics(
                            image: true,
                            label: 'Foto elegida',
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(
                                SereniaRadius.lg,
                              ),
                              child: Container(
                                height: _previewHeight,
                                color: SereniaColors.teal50,
                                child: Image.memory(
                                  state.photo,
                                  fit: BoxFit.cover,
                                  gaplessPlayback: true,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: SereniaSpacing.gap),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: ActionLink(
                              label: 'Elegir otra foto',
                              onPressed: state.sending
                                  ? null
                                  : () => _pickAnother(context),
                            ),
                          ),
                          const SizedBox(height: SereniaSpacing.gap),
                          Text(
                            '$_olderAdultFirstName la verá en su app, en '
                            'Familia › Fotos, con tu nombre.',
                            style: const TextStyle(
                              color: SereniaColors.neutro700,
                              fontSize: 15,
                              height: 22 / 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: SereniaSpacing.gap),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: SereniaSpacing.gap,
                      children: [
                        if (state.error != null) AlertBanner(state.error!),
                        PrimaryButton(
                          label: 'Enviar a $_olderAdultFirstName',
                          icon: Icons.send_rounded,
                          loading: state.sending,
                          onPressed: viewModel.send,
                        ),
                        AffectiveButton(
                          label: 'Cancelar',
                          onPressed: state.sending
                              ? null
                              : () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
