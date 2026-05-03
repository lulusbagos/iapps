import '../data/mock_database.dart';
import '../models/app_models.dart';

class PermissionEngine {
  PermissionEngine(this.user);

  final UserProfile user;

  late final Map<String, Set<PermissionAction>> _actionCache =
      _buildActionCache();

  late final Set<String> _databaseAllowedModules =
      _buildDatabaseAllowedModules();

  Role get role => roles.firstWhere((item) => item.id == user.roleId);

  Department get department {
    return departments.firstWhere((item) => item.id == user.departmentId);
  }

  Company get company =>
      companies.firstWhere((item) => item.id == user.companyId);

  ModulePolicyConfig _policyFor(String moduleId) {
    for (final policy in modulePolicyConfigs) {
      if (policy.moduleId == moduleId) {
        return policy;
      }
    }
    return modulePolicyConfigs.firstWhere((item) => item.moduleId == '*');
  }

  bool canView(String moduleId) => _can(PermissionAction.view, moduleId);
  bool canCreate(String moduleId) => _can(PermissionAction.create, moduleId);
  bool canEdit(String moduleId) => _can(PermissionAction.edit, moduleId);
  bool canDelete(String moduleId) => _can(PermissionAction.delete, moduleId);
  bool canApprove(String moduleId) => _can(PermissionAction.approve, moduleId);
  bool canExport(String moduleId) => _can(PermissionAction.export, moduleId);
  bool canConfigure(String moduleId) =>
      _can(PermissionAction.configure, moduleId);

  bool canAccessSensitive(ModuleConfig module) {
    if (!module.sensitive) {
      return true;
    }
    return canConfigure(module.id) ||
        canApprove(module.id) ||
        user.permissionLevel >= 55;
  }

  bool canAccessSite(String site) {
    return user.siteAccess.contains(site) || user.siteAccess.contains('All');
  }

  bool canAccessByDatabasePolicy(String moduleId) {
    return _databaseAllowedModules.contains(moduleId);
  }

  Set<String> _buildDatabaseAllowedModules() {
    final allowed = <String>{};
    for (final module in modules) {
      if (_passesDatabasePolicy(module.id)) {
        allowed.add(module.id);
      }
    }
    return allowed;
  }

  bool _passesDatabasePolicy(String moduleId) {
    final policy = _policyFor(moduleId);
    if (!policy.enabled) {
      return false;
    }
    if (user.permissionLevel < policy.minPermissionLevel) {
      return false;
    }
    if (policy.allowedCompanyIds.isNotEmpty &&
        !policy.allowedCompanyIds.contains(user.companyId)) {
      return false;
    }
    if (policy.allowedSites.isNotEmpty) {
      final hasSiteMatch =
          policy.allowedSites.contains(user.siteLocation) ||
          user.siteAccess.any(policy.allowedSites.contains);
      if (!hasSiteMatch) {
        return false;
      }
    }
    if (policy.allowedJobTags.isNotEmpty) {
      final position = user.jobPosition.toLowerCase();
      final matchedTag = policy.allowedJobTags.any(
        (tag) => position.contains(tag.toLowerCase()),
      );
      final privilegedRole =
          role.id == 'super_admin' ||
          role.id == 'executive' ||
          user.permissionLevel >= 95;
      if (!matchedTag && !privilegedRole) {
        return false;
      }
    }
    return true;
  }

  List<ModuleConfig> availableModules() {
    final allowed =
        modules
            .where((module) => canView(module.id))
            .where((module) => canAccessByDatabasePolicy(module.id))
            .toList()
          ..sort((a, b) => a.nameEn.compareTo(b.nameEn));
    return allowed;
  }

  List<MenuItemConfig> availableMenuItems() {
    final allowed =
        menuItems
            .where((item) => canView(item.moduleId))
            .where((item) => canAccessByDatabasePolicy(item.moduleId))
            .toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return allowed;
  }

  List<ApprovalMatrixEntry> availableApprovalRules() {
    return approvalMatrix.where((item) {
      final roleAllowed = item.approverRoleIds.contains(user.roleId);
      final levelAllowed = user.permissionLevel >= item.minPermissionLevel;
      final departmentAllowed =
          item.departmentId == null || item.departmentId == user.departmentId;
      return roleAllowed &&
          levelAllowed &&
          departmentAllowed &&
          canApprove(item.moduleId);
    }).toList();
  }

  Set<PermissionAction> actionsFor(String moduleId) {
    return _actionCache[moduleId] ?? const <PermissionAction>{};
  }

  bool _can(PermissionAction action, String moduleId) {
    if (!canAccessByDatabasePolicy(moduleId)) {
      return false;
    }
    final actions = actionsFor(moduleId);
    return actions.contains(action);
  }

  Map<String, Set<PermissionAction>> _buildActionCache() {
    final cache = <String, Set<PermissionAction>>{};
    for (final module in modules) {
      final actions = <PermissionAction>{};
      for (final rule in _matchedRules(module.id)) {
        actions.addAll(rule.actions);
      }
      if (actions.isNotEmpty) {
        cache[module.id] = actions;
      }
    }
    return cache;
  }

  Iterable<PermissionRule> _matchedRules(String moduleId) sync* {
    for (final rule in rolePermissions) {
      if (rule.sourceId == user.roleId &&
          (rule.moduleId == moduleId || rule.moduleId == '*')) {
        yield rule;
      }
    }
    for (final rule in departmentPermissions) {
      if (rule.sourceId == user.departmentId &&
          (rule.moduleId == moduleId || rule.moduleId == '*')) {
        yield rule;
      }
    }
  }
}
