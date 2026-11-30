import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:serenia_app/core/authorized_image.dart';
import 'package:serenia_app/core/serenia_dimens.dart';
import 'package:serenia_app/core/widgets/load_error.dart';
import 'package:serenia_app/core/widgets/screen_header.dart';
import 'package:serenia_app/core/widgets/serenia_avatar.dart';
import 'package:serenia_app/core/widgets/serenia_snack_bar.dart';
import 'package:serenia_app/features/alertsandsafety/domain/alert_type.dart';
import 'package:serenia_app/features/alertsandsafety/domain/care_alert.dart';
import 'package:serenia_app/features/alertsandsafety/presentation/alert_people.dart';
import 'package:serenia_app/features/alertsandsafety/presentation/alert_presentation.dart';
import 'package:serenia_app/features/alertsandsafety/presentation/alerts_view_model.dart';
import 'package:serenia_app/features/alertsandsafety/presentation/emergency_banner.dart';
import 'package:serenia_app/features/alertsandsafety/presentation/inactivity_banner.dart';
import 'package:serenia_app/features/carecircle/domain/care_shift.dart';
import 'package:serenia_app/features/carecircle/domain/my_circle.dart';
import 'package:serenia_app/features/carecircle/presentation/today_shift_card.dart';
import 'package:serenia_app/features/dailycheckin/domain/check_in.dart';
import 'package:serenia_app/features/dailycheckin/presentation/check_in_date_format.dart';
import 'package:serenia_app/features/dailycheckin/presentation/check_in_presentation.dart';
import 'package:serenia_app/features/dailycheckin/presentation/check_in_status_card.dart';
import 'package:serenia_app/features/dailycheckin/presentation/day_mark.dart';
import 'package:serenia_app/features/dailycheckin/presentation/history_page.dart';
import 'package:serenia_app/features/home/presentation/home_view_model.dart';
import 'package:serenia_app/features/main/main_page.dart';
import 'package:serenia_app/features/wellbeingmonitoring/domain/small_win.dart';
import 'package:serenia_app/features/wellbeingmonitoring/domain/wellbeing_suggestion.dart';
import 'package:serenia_app/features/wellbeingmonitoring/presentation/small_wins_card.dart';
import 'package:serenia_app/features/wellbeingmonitoring/presentation/small_wins_texts.dart';
import 'package:serenia_app/features/wellbeingmonitoring/presentation/suggestion_card.dart';

class HomePage extends StatelessWidget {
  final HomeViewModel _viewModel;
  final AlertsViewModel _alertsViewModel;

  const new({
    super.key,
    required this._viewModel,
    required this._alertsViewModel,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _viewModel),
        BlocProvider.value(value: _alertsViewModel),
      ],
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const new();

  Future<void> _refresh(BuildContext context) {
    return Future.wait([
      context.read<HomeViewModel>().load(),
      context.read<AlertsViewModel>().load(),
    ]);
  }

  void _openHistory(BuildContext context, MyCircle circle) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HistoryPage(
          olderAdultId: circle.olderAdult.id,
          olderAdultFirstName: circle.olderAdultFirstName,
        ),
      ),
    );
  }

  Future<void> _takeIt(BuildContext context, CareAlert alert) async {
    final AlertsViewModel alerts = context.read<AlertsViewModel>();
    if (await context.read<HomeViewModel>().acknowledge(alert)) {
      await alerts.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final HomeViewModel viewModel = context.read<HomeViewModel>();

    return BlocConsumer<HomeViewModel, HomeState>(
      listenWhen: (previous, current) =>
          current.message != null && current.message != previous.message,
      listener: (context, state) {
        showSereniaSnackBar(context, state.message!);
        viewModel.clearMessage();
      },
      builder: (context, state) {
        final MyCircle? circle = state.circle;
        return Scaffold(
          body: SafeArea(
            child: circle == null
                ? _withoutCircle(state, viewModel)
                : RefreshIndicator(
                    onRefresh: () => _refresh(context),
                    child: BlocBuilder<AlertsViewModel, AlertsState>(
                      builder: (context, alertsState) => ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(
                          SereniaSpacing.screen,
                          SereniaSpacing.screen,
                          SereniaSpacing.screen,
                          SereniaSpacing.gap,
                        ),
                        children: [
                          for (final Widget section in _sections(
                            context,
                            state,
                            circle,
                            alertsState,
                          )) ...[
                            section,
                            const SizedBox(height: SereniaSpacing.cardInset),
                          ],
                        ],
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }

  Widget _withoutCircle(HomeState state, HomeViewModel viewModel) {
    return ListView(
      padding: const EdgeInsets.all(SereniaSpacing.screen),
      children: [
        const ScreenHeader(title: 'Inicio'),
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

  List<Widget> _sections(
    BuildContext context,
    HomeState state,
    MyCircle circle,
    AlertsState alertsState,
  ) {
    final DateTime now = DateTime.now();
    final String name = circle.olderAdultFirstName;
    final List<Widget> banners = _banners(context, state, alertsState, now);
    return [
      ScreenHeader(
        date: CheckInDateFormat.longDate(now),
        title: '¿Cómo amaneció $name?',
        trailing: SereniaAvatar(
          name: circle.olderAdult.fullName,
          photo: AuthorizedImage.provider(
            circle.olderAdult.photoUrl,
            state.token,
          ),
          size: SereniaSizes.avatar,
        ),
      ),
      ...banners,
      _checkInCard(context, state, circle, now),
      ?_suggestionCard(context, state, alertsState),
      ?_shiftCard(context, state),
      if (!banners.any((banner) => banner is InactivityBanner))
        ?_smallWinsCard(state, now),
    ];
  }

  List<Widget> _banners(
    BuildContext context,
    HomeState state,
    AlertsState alertsState,
    DateTime now,
  ) {
    final AlertPeople? people = alertsState.people;
    if (people == null) return const [];
    final List<CareAlert> open = alertsState.open;
    final HomeViewModel viewModel = context.read<HomeViewModel>();
    final String? phone = people.canCallOlderAdult
        ? people.olderAdultPhoneNumber
        : null;
    return [
      for (final CareAlert alert in open)
        if (alert.type == AlertType.emergency)
          EmergencyBanner(
            key: ValueKey(alert.id),
            olderAdultFirstName: people.olderAdultFirstName,
            at: alert.triggeredAt,
            alsoNotified: people.otherFamilyFirstNames,
            owner: alert.status.isAcknowledged ? alert.ownerLine(people) : null,
            onCall: phone == null ? null : () => viewModel.call(phone),
            onTakeIt: state.actingAlertId == null
                ? () => _takeIt(context, alert)
                : null,
          )
        else if (CheckInDateFormat.daysBetween(alert.triggeredAt, now) == 0)
          InactivityBanner(
            key: ValueKey(alert.id),
            olderAdultFirstName: people.olderAdultFirstName,
            body: _inactivityText(state.checkIn),
            owner: alert.status.isAcknowledged ? alert.ownerLine(people) : null,
            onCall: phone == null ? null : () => viewModel.call(phone),
            onTakeIt: state.actingAlertId == null
                ? () => _takeIt(context, alert)
                : null,
          ),
    ];
  }

  String _inactivityText(CheckIn? checkIn) {
    if (checkIn == null) {
      return 'Pasó el tiempo de su pregunta del día sin respuesta. Quizá una '
          'llamadita le alegre el día.';
    }
    final int hour = checkIn.scheduledFor.hour;
    final String moment = hour < 12
        ? 'la mañana'
        : hour < 19
        ? 'la tarde'
        : 'la noche';
    return 'Su pregunta era a las '
        '${CheckInDateFormat.time(checkIn.scheduledFor)} y pasó '
        '${CheckInDateFormat.window(checkIn.answerWindow)} sin respuesta. '
        'Quizá una llamadita le alegre $moment.';
  }

  Widget _checkInCard(
    BuildContext context,
    HomeState state,
    MyCircle circle,
    DateTime now,
  ) {
    if (state.checkInError != null) {
      return LoadError(
        message: state.checkInError!,
        onRetry: context.read<HomeViewModel>().load,
      );
    }
    final CheckInTexts texts = CheckInTexts.today(state.checkIn, now);
    return CheckInStatusCard(
      overline: 'Check-in de hoy',
      mark: DayMark.of(state.checkIn),
      title: texts.title,
      body: texts.body,
      question: texts.question,
      onHistory: () => _openHistory(context, circle),
    );
  }

  Widget? _suggestionCard(
    BuildContext context,
    HomeState state,
    AlertsState alertsState,
  ) {
    final WellbeingSuggestion? suggestion = state.suggestion;
    if (suggestion == null) return null;
    final HomeViewModel viewModel = context.read<HomeViewModel>();
    final AlertPeople? people = alertsState.people;
    final String? phone = people != null && people.canCallOlderAdult
        ? people.olderAdultPhoneNumber
        : null;
    return SuggestionCard.forStreak(
      key: ValueKey(suggestion.id),
      olderAdultFirstName: state.olderAdultFirstName,
      consecutiveDays: suggestion.consecutiveDays,
      onCall: phone == null ? null : () => viewModel.call(phone),
      onDismiss: state.dismissingSuggestion
          ? null
          : viewModel.dismissSuggestion,
    );
  }

  Widget? _smallWinsCard(HomeState state, DateTime now) {
    final List<CheckIn>? week = state.week;
    final List<SmallWin>? smallWins = state.smallWins;
    if (week == null || smallWins == null) return null;
    final DateTime monday = CheckInDateFormat.mondayOf(now);
    final SmallWinsTexts texts = SmallWinsTexts.of(smallWins, now);
    return SmallWinsCard(
      week: [
        for (int day = 0; day < DateTime.daysPerWeek; day++)
          _markOn(week, DateTime(monday.year, monday.month, monday.day + day)),
      ],
      goodDaysCount: texts.count,
      goodDaysText: texts.days,
      emptyText: texts.goodDays == 0 ? SmallWinsTexts.noGoodDays : null,
    );
  }

  DayMark? _markOn(List<CheckIn> week, DateTime day) {
    for (final CheckIn checkIn in week) {
      if (CheckInDateFormat.daysBetween(checkIn.date, day) == 0) {
        return DayMark.of(checkIn);
      }
    }
    return null;
  }

  Widget? _shiftCard(BuildContext context, HomeState state) {
    final CareShift? shift = state.shift;
    if (shift == null) return null;
    return TodayShiftCard.forToday(
      isMine: shift.isMine,
      assigneeFirstName: state.shiftAssigneeFirstName,
      onTap: () => MainPage.showCareShifts(context),
    );
  }
}
