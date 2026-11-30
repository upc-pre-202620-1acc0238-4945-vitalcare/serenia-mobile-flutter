import 'package:serenia_app/features/alertsandsafety/domain/alert_status.dart';
import 'package:serenia_app/features/alertsandsafety/domain/alert_type.dart';

class CareAlert {
  final String id;
  final String olderAdultId;
  final AlertType type;
  final AlertStatus status;
  final String? checkInId;
  final DateTime triggeredAt;
  final String? acknowledgedBy;
  final DateTime? acknowledgedAt;
  final String? resolvedBy;
  final DateTime? resolvedAt;

  const new({
    required this.id,
    required this.olderAdultId,
    required this.type,
    required this.status,
    this.checkInId,
    required this.triggeredAt,
    this.acknowledgedBy,
    this.acknowledgedAt,
    this.resolvedBy,
    this.resolvedAt,
  });

  CareAlert asResolvedBy(String userId, DateTime at) {
    return CareAlert(
      id: id,
      olderAdultId: olderAdultId,
      type: type,
      status: AlertStatus.resolved,
      checkInId: checkInId,
      triggeredAt: triggeredAt,
      acknowledgedBy: acknowledgedBy,
      acknowledgedAt: acknowledgedAt,
      resolvedBy: userId,
      resolvedAt: at,
    );
  }
}
