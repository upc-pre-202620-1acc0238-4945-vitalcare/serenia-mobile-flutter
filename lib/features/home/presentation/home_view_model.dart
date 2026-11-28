import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:serenia_app/core/error_messages.dart';
import 'package:serenia_app/core/session_storage.dart';
import 'package:serenia_app/features/alertsandsafety/application/acknowledge_alert_use_case.dart';
import 'package:serenia_app/features/alertsandsafety/application/call_older_adult_use_case.dart';
import 'package:serenia_app/features/alertsandsafety/domain/alert_state_conflict_exception.dart';
import 'package:serenia_app/features/alertsandsafety/domain/care_alert.dart';
import 'package:serenia_app/features/carecircle/application/get_care_shifts_use_case.dart';
import 'package:serenia_app/features/carecircle/application/get_my_circle_use_case.dart';
import 'package:serenia_app/features/carecircle/domain/care_shift.dart';
import 'package:serenia_app/features/carecircle/domain/my_circle.dart';
import 'package:serenia_app/features/dailycheckin/application/get_today_check_in_use_case.dart';
import 'package:serenia_app/features/dailycheckin/domain/check_in.dart';
import 'package:serenia_app/features/iam/application/get_user_use_case.dart';
import 'package:serenia_app/features/iam/domain/user.dart';

class HomeState {
  final bool loading;
  final String? loadError;
  final MyCircle? circle;
  final String? token;
  final CheckIn? checkIn;
  final String? checkInError;
  final CareShift? shift;
  final String? shiftAssigneeFirstName;
  final String? actingAlertId;
  final String? message;

  const new({
    this.loading = true,
    this.loadError,
    this.circle,
    this.token,
    this.checkIn,
    this.checkInError,
    this.shift,
    this.shiftAssigneeFirstName,
    this.actingAlertId,
    this.message,
  });

  String get olderAdultFirstName => circle?.olderAdultFirstName ?? '';

  HomeState copyWith({
    bool? loading,
    String? Function()? loadError,
    MyCircle? circle,
    String? token,
    CheckIn? Function()? checkIn,
    String? Function()? checkInError,
    CareShift? Function()? shift,
    String? Function()? shiftAssigneeFirstName,
    String? Function()? actingAlertId,
    String? Function()? message,
  }) {
    return HomeState(
      loading: loading ?? this.loading,
      loadError: loadError == null ? this.loadError : loadError(),
      circle: circle ?? this.circle,
      token: token ?? this.token,
      checkIn: checkIn == null ? this.checkIn : checkIn(),
      checkInError: checkInError == null ? this.checkInError : checkInError(),
      shift: shift == null ? this.shift : shift(),
      shiftAssigneeFirstName: shiftAssigneeFirstName == null
          ? this.shiftAssigneeFirstName
          : shiftAssigneeFirstName(),
      actingAlertId: actingAlertId == null
          ? this.actingAlertId
          : actingAlertId(),
      message: message == null ? this.message : message(),
    );
  }
}

class HomeViewModel extends Cubit<HomeState> {
  final GetMyCircleUseCase _getMyCircle;
  final GetTodayCheckInUseCase _getTodayCheckIn;
  final GetCareShiftsUseCase _getCareShifts;
  final GetUserUseCase _getUser;
  final AcknowledgeAlertUseCase _acknowledgeAlert;
  final CallOlderAdultUseCase _callOlderAdult;
  final SessionStorage _storage;

  new({
    required this._getMyCircle,
    required this._getTodayCheckIn,
    required this._getCareShifts,
    required this._getUser,
    required this._acknowledgeAlert,
    required this._callOlderAdult,
    required this._storage,
  }) : super(const HomeState());

  static const String noLink = 'Aún no tienes un familiar vinculado.';
  static const String callFailed =
      'No pudimos abrir el teléfono de tu celular. Intenta de nuevo.';
  static const String alertChanged =
      'Esta alerta ya cambió. La actualizamos para ti.';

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
      final Future<(CareShift?, String?)> loadingShift = _loadShift(circle);
      CheckIn? checkIn;
      String? checkInError;
      try {
        checkIn = await _getTodayCheckIn.execute(circle.olderAdult.id);
      } catch (e) {
        checkInError = ErrorMessages.from(e);
      }
      final (CareShift? shift, String? assignee) = await loadingShift;
      final String? token = await _storage.getToken();
      emit(
        state.copyWith(
          loading: false,
          loadError: () => null,
          circle: circle,
          token: token,
          checkIn: () => checkIn,
          checkInError: () => checkInError,
          shift: () => shift,
          shiftAssigneeFirstName: () => assignee,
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

  Future<(CareShift?, String?)> _loadShift(MyCircle circle) async {
    try {
      final DateTime now = DateTime.now();
      final DateTime today = DateTime(now.year, now.month, now.day);
      final List<CareShift> days = await _getCareShifts.execute(
        circle.careCircleId,
        today,
        today,
      );
      if (days.isEmpty) return (null, null);
      final CareShift shift = days.first;
      final String? assigneeId = shift.assigneeId;
      if (shift.isMine || assigneeId == null) return (shift, null);
      final User assignee = await _getUser.execute(assigneeId);
      return (shift, assignee.fullName.trim().split(RegExp(r'\s+')).first);
    } catch (_) {
      return (null, null);
    }
  }

  Future<bool> acknowledge(CareAlert alert) async {
    if (state.actingAlertId != null) return false;
    emit(state.copyWith(actingAlertId: () => alert.id));
    try {
      await _acknowledgeAlert.execute(alert);
      emit(state.copyWith(actingAlertId: () => null));
      return true;
    } on AlertStateConflictException {
      emit(
        state.copyWith(actingAlertId: () => null, message: () => alertChanged),
      );
      return true;
    } catch (e) {
      emit(
        state.copyWith(
          actingAlertId: () => null,
          message: () => ErrorMessages.from(e),
        ),
      );
      return false;
    }
  }

  Future<void> call(String phoneNumber) async {
    final bool opened = await _callOlderAdult.execute(phoneNumber);
    if (isClosed || opened) return;
    emit(state.copyWith(message: () => callFailed));
  }

  void clearMessage() {
    emit(state.copyWith(message: () => null));
  }
}
