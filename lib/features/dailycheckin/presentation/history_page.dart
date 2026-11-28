import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:serenia_app/core/serenia_colors.dart';
import 'package:serenia_app/core/serenia_dimens.dart';
import 'package:serenia_app/core/service_locator.dart';
import 'package:serenia_app/core/widgets/back_link.dart';
import 'package:serenia_app/core/widgets/choice_chips_row.dart';
import 'package:serenia_app/core/widgets/empty_state.dart';
import 'package:serenia_app/core/widgets/load_error.dart';
import 'package:serenia_app/core/widgets/screen_header.dart';
import 'package:serenia_app/features/dailycheckin/application/get_check_in_history_use_case.dart';
import 'package:serenia_app/features/dailycheckin/domain/check_in.dart';
import 'package:serenia_app/features/dailycheckin/presentation/check_in_date_format.dart';
import 'package:serenia_app/features/dailycheckin/presentation/check_in_detail_page.dart';
import 'package:serenia_app/features/dailycheckin/presentation/check_in_presentation.dart';
import 'package:serenia_app/features/dailycheckin/presentation/day_mark.dart';
import 'package:serenia_app/features/dailycheckin/presentation/history_row.dart';
import 'package:serenia_app/features/dailycheckin/presentation/history_view_model.dart';

class HistoryPage extends StatelessWidget {
  final String _olderAdultId;
  final String _olderAdultFirstName;

  const new({
    super.key,
    required this._olderAdultId,
    required this._olderAdultFirstName,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          getIt<HistoryViewModel>(param1: _olderAdultId)..load(),
      child: _HistoryView(olderAdultFirstName: _olderAdultFirstName),
    );
  }
}

class _HistoryView extends StatelessWidget {
  final String _olderAdultFirstName;

  const new({required this._olderAdultFirstName});

  void _openDetail(BuildContext context, HistoryState state, CheckIn checkIn) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CheckInDetailPage(
          checkIn: checkIn,
          week: state.weekOf(checkIn.date),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final HistoryViewModel viewModel = context.read<HistoryViewModel>();

    return BlocBuilder<HistoryViewModel, HistoryState>(
      builder: (context, state) {
        return Scaffold(
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: viewModel.load,
              child: LayoutBuilder(
                builder: (context, constraints) => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    SereniaSpacing.screen,
                    SereniaSpacing.sm,
                    SereniaSpacing.screen,
                    SereniaSpacing.gap,
                  ),
                  children: [
                    const BackLink(parent: 'Inicio'),
                    const SizedBox(height: SereniaSpacing.tight),
                    ScreenHeader(title: 'Historial de $_olderAdultFirstName'),
                    const SizedBox(height: SereniaSpacing.tight),
                    ..._content(context, state, viewModel, constraints),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _content(
    BuildContext context,
    HistoryState state,
    HistoryViewModel viewModel,
    BoxConstraints constraints,
  ) {
    if (state.loading && state.checkIns.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.all(SereniaSpacing.xl),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (state.loadError != null) {
      return [LoadError(message: state.loadError!, onRetry: viewModel.load)];
    }
    if (state.checkIns.isEmpty) {
      return [
        SizedBox(
          height: constraints.maxHeight * 0.6,
          child: EmptyState(
            icon: Icons.calendar_month_outlined,
            tint: SereniaColors.teal100,
            iconColor: SereniaColors.teal800,
            title: 'Aún no hay registros',
            body:
                'Cuando $_olderAdultFirstName responda su primera pregunta '
                'del día, aparecerá aquí.',
          ),
        ),
      ];
    }
    final DateTime now = DateTime.now();
    final List<HistoryWeek> weeks = state.weeks;
    return [
      ChoiceChipsRow<HistoryFilter>(
        options: [
          for (final HistoryFilter filter in HistoryFilter.values)
            (filter, filter.label),
        ],
        selected: state.filter,
        onSelected: viewModel.selectFilter,
      ),
      if (weeks.isEmpty)
        Padding(
          padding: const EdgeInsets.only(top: SereniaSpacing.lg),
          child: Text(
            'No hay días con «${state.filter.label}» en los últimos '
            '${GetCheckInHistoryUseCase.monthsBack} meses.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: SereniaColors.neutro700,
              fontSize: 16,
              height: 24 / 16,
            ),
          ),
        ),
      for (final HistoryWeek week in weeks) ...[
        Padding(
          padding: const EdgeInsets.only(
            top: SereniaSpacing.gap,
            bottom: SereniaSpacing.sm,
          ),
          child: Semantics(
            header: true,
            child: Text(
              CheckInDateFormat.weekTitle(week.start, now),
              style: const TextStyle(
                color: SereniaColors.neutro700,
                fontSize: 15,
                height: 20 / 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        for (final CheckIn checkIn in week.checkIns)
          Padding(
            padding: const EdgeInsets.only(bottom: SereniaSpacing.sm),
            child: _row(context, state, checkIn, now),
          ),
      ],
    ];
  }

  Widget _row(
    BuildContext context,
    HistoryState state,
    CheckIn checkIn,
    DateTime now,
  ) {
    final CheckInTexts texts = CheckInTexts.historyRow(checkIn, now);
    return HistoryRow(
      mark: DayMark.of(checkIn),
      title: texts.title,
      subtitle: texts.body,
      onTap: () => _openDetail(context, state, checkIn),
    );
  }
}
