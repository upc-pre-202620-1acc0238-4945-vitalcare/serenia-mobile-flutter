import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:serenia_app/core/serenia_dimens.dart';
import 'package:serenia_app/core/widgets/back_link.dart';
import 'package:serenia_app/core/widgets/screen_header.dart';
import 'package:serenia_app/features/socialcompanionship/presentation/audio_message_list.dart';
import 'package:serenia_app/features/socialcompanionship/presentation/empty_messages_card.dart';
import 'package:serenia_app/features/socialcompanionship/presentation/messages_view_model.dart';

class AllAudiosPage extends StatelessWidget {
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
                  ScreenHeader(title: 'Audios de $name'),
                  const SizedBox(height: SereniaSpacing.md),
                  if (state.audios.isEmpty)
                    NoAudiosCard(olderAdultFirstName: name)
                  else
                    AudioMessageList(
                      audios: state.audios,
                      state: state,
                      onToggle: viewModel.toggle,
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
