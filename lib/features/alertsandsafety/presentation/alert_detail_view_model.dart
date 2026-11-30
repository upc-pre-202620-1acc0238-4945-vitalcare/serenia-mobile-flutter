import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:serenia_app/core/error_messages.dart';
import 'package:serenia_app/features/alertsandsafety/application/acknowledge_alert_use_case.dart';
import 'package:serenia_app/features/alertsandsafety/application/call_older_adult_use_case.dart';
import 'package:serenia_app/features/alertsandsafety/domain/alert_state_conflict_exception.dart';
import 'package:serenia_app/features/alertsandsafety/domain/care_alert.dart';
import 'package:serenia_app/features/alertsandsafety/presentation/alert_presentation.dart';
import 'package:serenia_app/features/dailycheckin/application/get_check_in_use_case.dart';
import 'package:serenia_app/features/dailycheckin/domain/check_in.dart';

enum AlertDetailResult { resolved, outdated }

class AlertDetailState {
  final CareAlert alert;
  final CheckIn? checkIn;
  final bool acting;
  final String? error;
  final AlertDetailResult? result;

  const new({
    required this.alert,
    this.checkIn,
    this.acting = false,
    this.error,
    this.result,
  });

  AlertDetailState copyWith({
    CareAlert? alert,
    CheckIn? checkIn,
    bool? acting,
    String? Function()? error,
    AlertDetailResult? result,
  }) {
    return AlertDetailState(
      alert: alert ?? this.alert,
      checkIn: checkIn ?? this.checkIn,
      acting: acting ?? this.acting,
      error: error == null ? this.error : error(),
      result: result ?? this.result,
    );
  }
}

class AlertDetailViewModel extends Cubit<AlertDetailState> {
  final AcknowledgeAlertUseCase _acknowledge;
  final GetCheckInUseCase _getCheckIn;
  final CallOlderAdultUseCase _callOlderAdult;

  new({
    required this._acknowledge,
    required this._getCheckIn,
    required this._callOlderAdult,
    required CareAlert alert,
  }) : super(AlertDetailState(alert: alert));

  static const String callFailed =
      'No pudimos abrir el teléfono de tu celular. Intenta de nuevo.';

  Future<void> call(String phoneNumber) async {
    final bool opened = await _callOlderAdult.execute(phoneNumber);
    if (isClosed) return;
    emit(state.copyWith(error: () => opened ? null : callFailed));
  }

  Future<void> loadCheckIn() async {
    final CareAlert alert = state.alert;
    final String? checkInId = alert.checkInId;
    if (alert.isEmergency || checkInId == null) return;
    try {
      final CheckIn? checkIn = await _getCheckIn.execute(
        alert.olderAdultId,
        checkInId,
        alert.triggeredAt,
      );
      if (!isClosed && checkIn != null) emit(state.copyWith(checkIn: checkIn));
    } catch (_) {}
  }

  Future<void> acknowledge() async {
    if (state.acting) return;
    emit(state.copyWith(acting: true, error: () => null));
    try {
      final CareAlert updated = await _acknowledge.execute(state.alert);
      emit(state.copyWith(alert: updated, acting: false));
    } on AlertStateConflictException {
      emit(state.copyWith(acting: false, result: AlertDetailResult.outdated));
    } catch (e) {
      emit(state.copyWith(acting: false, error: () => ErrorMessages.from(e)));
    }
  }

  void resolve() {
    if (state.acting) return;
    emit(state.copyWith(result: AlertDetailResult.resolved));
  }
}
