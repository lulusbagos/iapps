enum AppLanguage { en, id }

enum PermissionAction { view, create, edit, delete, approve, export, configure }

extension PermissionActionKey on PermissionAction {
  String get key {
    switch (this) {
      case PermissionAction.view:
        return 'view';
      case PermissionAction.create:
        return 'create';
      case PermissionAction.edit:
        return 'edit';
      case PermissionAction.delete:
        return 'delete';
      case PermissionAction.approve:
        return 'approve';
      case PermissionAction.export:
        return 'export';
      case PermissionAction.configure:
        return 'configure';
    }
  }
}

class Department {
  const Department({
    required this.id,
    required this.nameEn,
    required this.nameId,
    required this.siteScope,
  });

  final String id;
  final String nameEn;
  final String nameId;
  final List<String> siteScope;
}

class Company {
  const Company({
    required this.id,
    required this.nameEn,
    required this.nameId,
    required this.primaryColor,
    required this.secondaryColor,
    required this.surfaceColor,
    required this.panelColor,
  });

  final String id;
  final String nameEn;
  final String nameId;
  final int primaryColor;
  final int secondaryColor;
  final int surfaceColor;
  final int panelColor;
}

class Role {
  const Role({
    required this.id,
    required this.nameEn,
    required this.nameId,
    required this.permissionLevel,
    required this.homeType,
    required this.descriptionEn,
    required this.descriptionId,
  });

  final String id;
  final String nameEn;
  final String nameId;
  final int permissionLevel;
  final String homeType;
  final String descriptionEn;
  final String descriptionId;
}

class ModuleConfig {
  const ModuleConfig({
    required this.id,
    required this.nameEn,
    required this.nameId,
    required this.departmentId,
    required this.iconKey,
    required this.summaryEn,
    required this.summaryId,
    this.sensitive = false,
    this.critical = false,
  });

  final String id;
  final String nameEn;
  final String nameId;
  final String departmentId;
  final String iconKey;
  final String summaryEn;
  final String summaryId;
  final bool sensitive;
  final bool critical;
}

class MenuItemConfig {
  const MenuItemConfig({
    required this.id,
    required this.moduleId,
    required this.labelEn,
    required this.labelId,
    required this.route,
    required this.sortOrder,
  });

  final String id;
  final String moduleId;
  final String labelEn;
  final String labelId;
  final String route;
  final int sortOrder;
}

class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.companyId,
    required this.roleId,
    required this.departmentId,
    required this.jobPosition,
    required this.permissionLevel,
    required this.siteAccess,
    required this.siteLocation,
    required this.deviceId,
    required this.deviceName,
    required this.sessionId,
  });

  final String id;
  final String name;
  final String companyId;
  final String roleId;
  final String departmentId;
  final String jobPosition;
  final int permissionLevel;
  final List<String> siteAccess;
  final String siteLocation;
  final String deviceId;
  final String deviceName;
  final String sessionId;
}

class PermissionRule {
  const PermissionRule({
    required this.sourceId,
    required this.moduleId,
    required this.actions,
  });

  final String sourceId;
  final String moduleId;
  final Set<PermissionAction> actions;
}

class ApprovalMatrixEntry {
  const ApprovalMatrixEntry({
    required this.id,
    required this.moduleId,
    required this.approverRoleIds,
    required this.minPermissionLevel,
    required this.descriptionEn,
    required this.descriptionId,
    this.departmentId,
    this.companyId,
    this.threshold,
  });

  final String id;
  final String moduleId;
  final List<String> approverRoleIds;
  final int minPermissionLevel;
  final String descriptionEn;
  final String descriptionId;
  final String? departmentId;
  final String? companyId;
  final double? threshold;
}

class AuditLogEntry {
  const AuditLogEntry({
    required this.auditId,
    required this.userId,
    required this.userName,
    required this.role,
    required this.department,
    required this.actionType,
    required this.module,
    required this.screenName,
    required this.entityType,
    required this.entityId,
    required this.oldValue,
    required this.newValue,
    required this.description,
    required this.timestamp,
    required this.deviceId,
    required this.deviceName,
    required this.appVersion,
    required this.ipAddress,
    required this.gpsLocation,
    required this.siteLocation,
    required this.status,
    required this.failureReason,
    required this.requestId,
    required this.sessionId,
  });

  final String auditId;
  final String userId;
  final String userName;
  final String role;
  final String department;
  final String actionType;
  final String module;
  final String screenName;
  final String entityType;
  final String entityId;
  final Map<String, Object?> oldValue;
  final Map<String, Object?> newValue;
  final String description;
  final DateTime timestamp;
  final String deviceId;
  final String deviceName;
  final String appVersion;
  final String ipAddress;
  final String gpsLocation;
  final String siteLocation;
  final String status;
  final String failureReason;
  final String requestId;
  final String sessionId;

  bool get isCritical {
    return actionType == 'delete_data' ||
        actionType == 'failed_login' ||
        actionType == 'change_role' ||
        actionType == 'change_permission' ||
        actionType == 'change_approval_matrix' ||
        status == 'failed';
  }
}
