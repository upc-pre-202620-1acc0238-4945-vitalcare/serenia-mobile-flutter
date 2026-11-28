import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:serenia_app/core/serenia_dimens.dart';
import 'package:serenia_app/core/widgets/back_link.dart';
import 'package:serenia_app/core/widgets/screen_header.dart';
import 'package:serenia_app/features/socialcompanionship/presentation/empty_messages_card.dart';
import 'package:serenia_app/features/socialcompanionship/presentation/messages_view_model.dart';
import 'package:serenia_app/features/socialcompanionship/presentation/photo_grid.dart';
import 'package:serenia_app/features/socialcompanionship/presentation/photos_hint.dart';

class AllPhotosPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final MessagesViewModel viewModel = context.read<MessagesViewModel>();

    return BlocBuilder<MessagesViewModel, MessagesState>(
      builder: (context, state) {
        final String name = state.olderAdultFirstName;
        return Scaffold(
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: viewModel.load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  SereniaSpacing.screen,
                  SereniaSpacing.sm,
                  SereniaSpacing.screen,
                  SereniaSpacing.screen,
                ),
                children: [
                  const BackLink(parent: 'Mensajes'),
                  const SizedBox(height: SereniaSpacing.gap),
                  ScreenHeader(title: 'Fotos para $name'),
                  const SizedBox(height: SereniaSpacing.tight),
                  PhotosHint(olderAdultFirstName: name),
                  const SizedBox(height: SereniaSpacing.md),
                  if (state.photos.isEmpty)
                    NoPhotosCard(olderAdultFirstName: name)
                  else
                    PhotoGrid(
                      photos: state.photos,
                      token: state.token,
                      isMine: state.isMine,
                      justSentPhotoId: state.justSentPhotoId,
                      localPhotos: state.sentPhotoBytes,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
