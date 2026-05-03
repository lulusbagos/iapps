import '../models/app_models.dart';

const departmentPermissions = <PermissionRule>[
  PermissionRule(
    sourceId: 'mine_ops',
    moduleId: 'incident_report',
    actions: {PermissionAction.view, PermissionAction.create},
  ),
  PermissionRule(
    sourceId: 'hauling',
    moduleId: 'incident_log',
    actions: {PermissionAction.view, PermissionAction.create},
  ),
  PermissionRule(
    sourceId: 'port_shipping',
    moduleId: 'incident_report',
    actions: {PermissionAction.view, PermissionAction.create},
  ),
  PermissionRule(
    sourceId: 'security',
    moduleId: 'permit_to_work',
    actions: {PermissionAction.view},
  ),
  PermissionRule(
    sourceId: 'hse',
    moduleId: 'gate_scan',
    actions: {PermissionAction.view},
  ),
  PermissionRule(
    sourceId: 'environment',
    moduleId: 'incident_report',
    actions: {PermissionAction.view},
  ),
  PermissionRule(
    sourceId: 'contractor',
    moduleId: 'permit_to_work',
    actions: {PermissionAction.view},
  ),
];
