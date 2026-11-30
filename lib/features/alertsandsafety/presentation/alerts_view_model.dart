import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:serenia_app/core/error_messages.dart';
import 'package:serenia_app/features/alertsandsafety/application/get_alerts_use_case.dart';
import 'package:serenia_app/features/alertsandsafety/application/resolve_alert_use_case.dart';
import 'package:serenia_app/features/alertsandsafety/domain/alert_state_conflict_exception.dart';
import 'package:serenia_app/features/alertsandsafety/domain/care_alert.dart';
import 'package:serenia_app/features/alertsandsafety/presentation/alert_people.dart';
import 'package:serenia_app/features/carecircle/application/get_circle_members_use_case.dart';
import 'package:serenia_app/features/carecircle/application/get_my_circle_use_case.dart';
import 'package:serenia_app/features/carecircle/domain/circle_member.dart';
import 'package:serenia_app/features/carecircle/domain/my_circle.dart';
import 'package:serenia_app/features/iam/application/get_user_use_case.dart';
import 'package:serenia_app/features/iam/domain/user.dart';

class AlertsState {
  final bool loading;
  final String? loadError;
  final List<CareAlert> alerts;
  final AlertPeople? people;
  final String? message;
  final bool undoable;

  const new({
    this.loading = true,
    this.loadError,
    this.alerts = const [],
    this.people,
    this.message,
    this.undoable = false,
  });

  List<CareAlert> get open {
    return alerts.where((alert) => alert.status.isOpen).toList();
  }

  int get openCount => open.length;

  List<CareAlert> get previous {
    return alerts.where((alert) => alert.status.isResolved).toList();
  }

  AlertsState copyWith({
    bool? loading,
    String? Function()? loadError,
    List<CareAlert>? alerts,
    AlertPeople? people,
    String? Function()? message,
    bool? undoable,
  }) {
    return AlertsState(
      loading: loading ?? this.loading,
      loadError: loadError == null ? this.loadError : loadError(),
      alerts: alerts ?? this.alerts,
      people: people ?? this.people,
      message: message == null ? this.message : message(),
      undoable: undoable ?? this.undoable,
    );
  }
}

class AlertsViewModel extends Cubit<AlertsState> {
  final GetMyCircleUseCase _getMyCircle;
  final GetAlertsUseCase _getAlerts;
  final GetUserUseCase _getUser;
  final GetCircleMembersUseCase _getCircleMembers;
  final ResolveAlertUseCase _resolve;

  new({
    required this._getMyCircle,
    required this._getAlerts,
    required this._getUser,
    required this._getCircleMembers,
    required this._resolve,
  }) : super(const AlertsState());

  static const String noLink = 'Aún no tienes un familiar vinculado.';
  static const String alertChanged =
      'Esta alerta ya cambió. La actualizamos para ti.';
  static const Duration undoWindow = Duration(seconds: 6);

  final Map<String, String> _firstNames = {};
  CareAlert? _pendingResolution;
  Timer? _resolveTimer;

  Future<void> load() async {
    if (state.people == null) {
      emit(state.copyWith(loading: true, loadError: () => null));
    }
    try {
      final MyCircle? circle = await _getMyCircle.execute();
      if (circle == null) {
        emit(state.copyWith(loading: false, loadError: () => noLink));
        return;
      }
      final Future<List<CircleMember>> loadingMembers = _loadMembers(
        circle.careCircleId,
      );
      final List<CareAlert> alerts = await _getAlerts.execute(
        circle.olderAdult.id,
      );
      final List<CircleMember> members = await loadingMembers;
      for (final CircleMember member in members) {
        _firstNames[member.userId] = member.firstName;
      }
      await _loadFirstNames(alerts, circle.myUserId);
      emit(
        state.copyWith(
          loading: false,
          loadError: () => null,
          alerts: _withPendingResolution(alerts, circle.myUserId),
          people: AlertPeople(
            myUserId: circle.myUserId,
            olderAdultFirstName: circle.olderAdultFirstName,
            olderAdultPhoneNumber: circle.olderAdult.phoneNumber,
            familyFirstNames: [for (final m in members) m.firstName],
            otherFamilyFirstNames: [
              for (final m in members)
                if (!m.isMe) m.firstName,
            ],
            firstNames: Map.of(_firstNames),
          ),
        ),
      );
    } catch (e) {
      if (state.people == null) {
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

  Future<List<CircleMember>> _loadMembers(String careCircleId) async {
    try {
      return await _getCircleMembers.execute(careCircleId);
    } catch (_) {
      return const [];
    }
  }

  Future<void> _loadFirstNames(List<CareAlert> alerts, String myUserId) async {
    final Set<String> userIds = {
      for (final CareAlert alert in alerts) ...[
        ?alert.acknowledgedBy,
        ?alert.resolvedBy,
      ],
    }..removeWhere((id) => id == myUserId || _firstNames.containsKey(id));

    await Future.wait(
      userIds.map((userId) async {
        try {
          final User user = await _getUser.execute(userId);
          _firstNames[userId] = user.fullName
              .trim()
              .split(RegExp(r'\s+'))
              .first;
        } catch (_) {}
      }),
    );
  }

  List<CareAlert> _withPendingResolution(
    List<CareAlert> alerts,
    String myUserId,
  ) {
    final CareAlert? pending = _pendingResolution;
    if (pending == null) return alerts;
    return [
      for (final CareAlert alert in alerts)
        if (alert.id == pending.id && alert.status.isOpen)
          alert.asResolvedBy(myUserId, DateTime.now())
        else
          alert,
    ];
  }

  Future<void> resolveLater(String alertId) async {
    final AlertPeople? people = state.people;
    final int index = state.alerts.indexWhere((alert) => alert.id == alertId);
    if (people == null || index < 0) return;
    final CareAlert alert = state.alerts[index];
    if (alert.status.isResolved) {
      emit(state.copyWith(message: () => alertChanged));
      return;
    }
    await _commitResolution();
    if (isClosed) return;
    _pendingResolution = alert;
    _resolveTimer = Timer(undoWindow, _commitResolution);
    emit(
      state.copyWith(
        alerts: _replace(alert.asResolvedBy(people.myUserId, DateTime.now())),
        message: () => people.resolvedMessage,
        undoable: true,
      ),
    );
  }

  void undoResolution() {
    final CareAlert? pending = _pendingResolution;
    if (pending == null) return;
    _resolveTimer?.cancel();
    _resolveTimer = null;
    _pendingResolution = null;
    emit(state.copyWith(alerts: _replace(pending)));
  }

  List<CareAlert> _replace(CareAlert updated) {
    return [
      for (final CareAlert alert in state.alerts)
        alert.id == updated.id ? updated : alert,
    ];
  }

  Future<void> _commitResolution() async {
    final CareAlert? pending = _pendingResolution;
    if (pending == null) return;
    _resolveTimer?.cancel();
    _resolveTimer = null;
    _pendingResolution = null;
    try {
      await _resolve.execute(pending);
    } on AlertStateConflictException {
      if (!isClosed) emit(state.copyWith(message: () => alertChanged));
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          alerts: _replace(pending),
          message: () => ErrorMessages.from(e),
        ),
      );
      return;
    }
    if (!isClosed) await load();
  }

  void showMessage(String message) {
    emit(state.copyWith(message: () => message));
  }

  void clearMessage() {
    emit(state.copyWith(message: () => null, undoable: false));
  }

  @override
  Future<void> close() {
    final CareAlert? pending = _pendingResolution;
    _resolveTimer?.cancel();
    _pendingResolution = null;
    if (pending != null) {
      unawaited(_resolve.execute(pending).catchError((_) => pending));
    }
    return super.close();
  }
}
