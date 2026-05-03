import '../data/mock_database.dart';
import '../models/app_models.dart';
import 'permissions.dart';

class AuditLogger {
  AuditLogger() : _logs = List<AuditLogEntry>.from(initialAuditLogs);

  final List<AuditLogEntry> _logs;
  final List<AuditLogEntry> _offlineQueue = [];
  bool isOnline = true;
  int _sequence = 1000;

  List<AuditLogEntry> get logs {
    final sorted = List<AuditLogEntry>.from(_logs)
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return List.unmodifiable(sorted);
  }

  List<AuditLogEntry> get pendingQueue => List.unmodifiable(_offlineQueue);

  int get pendingCount => _offlineQueue.length;

  AuditLogEntry logAudit({
    required UserProfile user,
    required PermissionEngine permissions,
    required String actionType,
    required String module,
    required String screenName,
    required String entityType,
    required String entityId,
    required String description,
    Map<String, Object?> oldValue = const {},
    Map<String, Object?> newValue = const {},
    String status = 'success',
    String failureReason = '',
  }) {
    final entry = AuditLogEntry(
      auditId: 'audit-${_sequence++}',
      userId: user.id,
      userName: user.name,
      role: permissions.role.nameEn,
      department: permissions.department.nameEn,
      actionType: actionType,
      module: module,
      screenName: screenName,
      entityType: entityType,
      entityId: entityId,
      oldValue: oldValue,
      newValue: newValue,
      description: description,
      timestamp: DateTime.now(),
      deviceId: user.deviceId,
      deviceName: user.deviceName,
      appVersion: '1.0.0+1',
      ipAddress: _mockIp(user),
      gpsLocation: _mockGps(user.siteLocation),
      siteLocation: user.siteLocation,
      status: status,
      failureReason: failureReason,
      requestId: 'req-${DateTime.now().microsecondsSinceEpoch}',
      sessionId: user.sessionId,
    );
    if (isOnline) {
      _logs.add(entry);
    } else {
      _offlineQueue.add(entry);
    }
    return entry;
  }

  AuditLogEntry logView({
    required UserProfile user,
    required PermissionEngine permissions,
    required String module,
    required String entity,
  }) {
    return logAudit(
      user: user,
      permissions: permissions,
      actionType: 'view_sensitive_data',
      module: module,
      screenName: entity,
      entityType: 'screen',
      entityId: entity,
      description: 'Sensitive data viewed in $entity.',
    );
  }

  AuditLogEntry logCreate({
    required UserProfile user,
    required PermissionEngine permissions,
    required String module,
    required String entity,
    required Map<String, Object?> newValue,
  }) {
    return logAudit(
      user: user,
      permissions: permissions,
      actionType: 'create_data',
      module: module,
      screenName: entity,
      entityType: 'record',
      entityId: 'new-record',
      newValue: newValue,
      description: 'Created $entity data.',
    );
  }

  AuditLogEntry logUpdate({
    required UserProfile user,
    required PermissionEngine permissions,
    required String module,
    required String entity,
    required Map<String, Object?> oldValue,
    required Map<String, Object?> newValue,
  }) {
    return logAudit(
      user: user,
      permissions: permissions,
      actionType: 'edit_data',
      module: module,
      screenName: entity,
      entityType: 'record',
      entityId: 'record-001',
      oldValue: oldValue,
      newValue: newValue,
      description: 'Updated $entity data.',
    );
  }

  AuditLogEntry logDelete({
    required UserProfile user,
    required PermissionEngine permissions,
    required String module,
    required String entity,
    required Map<String, Object?> oldValue,
  }) {
    return logAudit(
      user: user,
      permissions: permissions,
      actionType: 'delete_data',
      module: module,
      screenName: entity,
      entityType: 'record',
      entityId: 'record-001',
      oldValue: oldValue,
      description: 'Deleted $entity data.',
    );
  }

  AuditLogEntry logApproval({
    required UserProfile user,
    required PermissionEngine permissions,
    required String module,
    required String entity,
    required String decision,
  }) {
    return logAudit(
      user: user,
      permissions: permissions,
      actionType: decision == 'rejected' ? 'reject_request' : 'approve_request',
      module: module,
      screenName: entity,
      entityType: 'approval',
      entityId: 'approval-001',
      oldValue: const {'status': 'Pending'},
      newValue: {'status': decision},
      description: 'Approval decision submitted: $decision.',
    );
  }

  AuditLogEntry logSecurityEvent({
    required UserProfile user,
    required PermissionEngine permissions,
    required String event,
    String status = 'success',
    String failureReason = '',
  }) {
    return logAudit(
      user: user,
      permissions: permissions,
      actionType: event,
      module: event == 'scan_qr' ? 'gate_scan' : 'security',
      screenName: 'Security Event',
      entityType: 'security_event',
      entityId: 'security-event',
      description: 'Security event captured: $event.',
      status: status,
      failureReason: failureReason,
    );
  }

  AuditLogEntry logSyncEvent({
    required UserProfile user,
    required PermissionEngine permissions,
    required String event,
  }) {
    return logAudit(
      user: user,
      permissions: permissions,
      actionType: 'sync_offline_data',
      module: 'sync',
      screenName: 'Offline Sync',
      entityType: 'sync_queue',
      entityId: 'offline-queue',
      newValue: {'event': event, 'pending': pendingCount},
      description: 'Offline sync event: $event.',
    );
  }

  int syncPending({
    required UserProfile user,
    required PermissionEngine permissions,
  }) {
    final count = _offlineQueue.length;
    _logs.addAll(_offlineQueue);
    _offlineQueue.clear();
    logSyncEvent(
      user: user,
      permissions: permissions,
      event: 'Synced $count pending audit logs',
    );
    return count;
  }

  String _mockIp(UserProfile user) {
    final suffix = user.id.codeUnits.fold<int>(10, (sum, item) => sum + item);
    return '10.${suffix % 90}.${user.permissionLevel}.${suffix % 200}';
  }

  String _mockGps(String site) {
    switch (site) {
      case 'North Pit':
        return '-3.9911, 116.1104';
      case 'Hauling Road':
        return '-3.9962, 116.1248';
      case 'Jetty 1':
      case 'Port':
        return '-3.9801, 116.1602';
      case 'Main Gate':
        return '-3.9901, 116.1010';
      case 'Sediment Pond':
        return '-4.0107, 116.1177';
      default:
        return '-3.9880, 116.0900';
    }
  }
}
