import '../models/app_models.dart';

const _view = {PermissionAction.view};
const _fieldOps = {
  PermissionAction.view,
  PermissionAction.create,
  PermissionAction.edit,
};
const _fieldReport = {
  PermissionAction.view,
  PermissionAction.create,
  PermissionAction.edit,
  PermissionAction.export,
};
const _financeOps = {
  PermissionAction.view,
  PermissionAction.create,
  PermissionAction.edit,
  PermissionAction.approve,
  PermissionAction.export,
};
const _adminOps = {
  PermissionAction.view,
  PermissionAction.create,
  PermissionAction.edit,
  PermissionAction.delete,
  PermissionAction.approve,
  PermissionAction.export,
  PermissionAction.configure,
};

const rolePermissions = <PermissionRule>[
  PermissionRule(sourceId: 'super_admin', moduleId: '*', actions: _adminOps),
  PermissionRule(
    sourceId: 'executive',
    moduleId: 'executive_dashboard',
    actions: {
      PermissionAction.view,
      PermissionAction.approve,
      PermissionAction.export,
    },
  ),
  PermissionRule(sourceId: 'executive', moduleId: 'mine', actions: _view),
  PermissionRule(sourceId: 'executive', moduleId: 'dispatch', actions: _view),
  PermissionRule(sourceId: 'executive', moduleId: 'equipment', actions: _view),
  PermissionRule(
    sourceId: 'executive',
    moduleId: 'production_report',
    actions: {PermissionAction.view, PermissionAction.export},
  ),
  PermissionRule(sourceId: 'executive', moduleId: 'fleet', actions: _view),
  PermissionRule(
    sourceId: 'executive',
    moduleId: 'cycle_time',
    actions: {PermissionAction.view, PermissionAction.export},
  ),
  PermissionRule(sourceId: 'executive', moduleId: 'stockpile', actions: _view),
  PermissionRule(sourceId: 'executive', moduleId: 'vessel', actions: _view),
  PermissionRule(
    sourceId: 'executive',
    moduleId: 'incident_report',
    actions: {PermissionAction.view, PermissionAction.approve},
  ),
  PermissionRule(
    sourceId: 'executive',
    moduleId: 'water_quality',
    actions: _view,
  ),
  PermissionRule(
    sourceId: 'executive',
    moduleId: 'budget',
    actions: {
      PermissionAction.view,
      PermissionAction.approve,
      PermissionAction.export,
    },
  ),
  PermissionRule(
    sourceId: 'executive',
    moduleId: 'approval',
    actions: {PermissionAction.view, PermissionAction.approve},
  ),
  PermissionRule(
    sourceId: 'executive',
    moduleId: 'audit_trail',
    actions: {PermissionAction.view, PermissionAction.export},
  ),
  PermissionRule(sourceId: 'mine_user', moduleId: 'mine', actions: _fieldOps),
  PermissionRule(
    sourceId: 'mine_user',
    moduleId: 'dispatch',
    actions: _fieldOps,
  ),
  PermissionRule(
    sourceId: 'mine_user',
    moduleId: 'equipment',
    actions: _fieldOps,
  ),
  PermissionRule(
    sourceId: 'mine_user',
    moduleId: 'production_report',
    actions: _fieldReport,
  ),
  PermissionRule(
    sourceId: 'hauling_user',
    moduleId: 'fleet',
    actions: _fieldOps,
  ),
  PermissionRule(
    sourceId: 'hauling_user',
    moduleId: 'truck_status',
    actions: _fieldOps,
  ),
  PermissionRule(
    sourceId: 'hauling_user',
    moduleId: 'route',
    actions: _fieldOps,
  ),
  PermissionRule(
    sourceId: 'hauling_user',
    moduleId: 'fuel',
    actions: _fieldReport,
  ),
  PermissionRule(
    sourceId: 'hauling_user',
    moduleId: 'cycle_time',
    actions: _fieldReport,
  ),
  PermissionRule(
    sourceId: 'port_user',
    moduleId: 'stockpile',
    actions: _fieldOps,
  ),
  PermissionRule(sourceId: 'port_user', moduleId: 'jetty', actions: _fieldOps),
  PermissionRule(sourceId: 'port_user', moduleId: 'barge', actions: _fieldOps),
  PermissionRule(sourceId: 'port_user', moduleId: 'vessel', actions: _fieldOps),
  PermissionRule(
    sourceId: 'port_user',
    moduleId: 'draft_survey',
    actions: _fieldReport,
  ),
  PermissionRule(
    sourceId: 'port_user',
    moduleId: 'shipping_document',
    actions: _fieldReport,
  ),
  PermissionRule(
    sourceId: 'hr_user',
    moduleId: 'attendance',
    actions: _fieldReport,
  ),
  PermissionRule(sourceId: 'hr_user', moduleId: 'roster', actions: _fieldOps),
  PermissionRule(
    sourceId: 'hr_user',
    moduleId: 'leave',
    actions: {
      PermissionAction.view,
      PermissionAction.create,
      PermissionAction.edit,
      PermissionAction.approve,
    },
  ),
  PermissionRule(
    sourceId: 'hr_user',
    moduleId: 'payroll_summary',
    actions: {PermissionAction.view, PermissionAction.export},
  ),
  PermissionRule(
    sourceId: 'hr_user',
    moduleId: 'employee_profile',
    actions: _fieldOps,
  ),
  PermissionRule(sourceId: 'hr_user', moduleId: 'training', actions: _fieldOps),
  PermissionRule(
    sourceId: 'security_user',
    moduleId: 'gate_scan',
    actions: _fieldOps,
  ),
  PermissionRule(
    sourceId: 'security_user',
    moduleId: 'visitor',
    actions: _fieldOps,
  ),
  PermissionRule(
    sourceId: 'security_user',
    moduleId: 'contractor_pass',
    actions: _fieldOps,
  ),
  PermissionRule(
    sourceId: 'security_user',
    moduleId: 'patrol',
    actions: _fieldOps,
  ),
  PermissionRule(
    sourceId: 'security_user',
    moduleId: 'access_control',
    actions: _fieldOps,
  ),
  PermissionRule(
    sourceId: 'security_user',
    moduleId: 'incident_log',
    actions: _fieldReport,
  ),
  PermissionRule(
    sourceId: 'hse_user',
    moduleId: 'incident_report',
    actions: {
      PermissionAction.view,
      PermissionAction.create,
      PermissionAction.edit,
      PermissionAction.approve,
      PermissionAction.export,
    },
  ),
  PermissionRule(
    sourceId: 'hse_user',
    moduleId: 'near_miss',
    actions: _fieldOps,
  ),
  PermissionRule(
    sourceId: 'hse_user',
    moduleId: 'safety_inspection',
    actions: {
      PermissionAction.view,
      PermissionAction.create,
      PermissionAction.edit,
      PermissionAction.approve,
    },
  ),
  PermissionRule(
    sourceId: 'hse_user',
    moduleId: 'permit_to_work',
    actions: {
      PermissionAction.view,
      PermissionAction.create,
      PermissionAction.edit,
      PermissionAction.approve,
    },
  ),
  PermissionRule(sourceId: 'hse_user', moduleId: 'jsa', actions: _fieldOps),
  PermissionRule(
    sourceId: 'hse_user',
    moduleId: 'emergency_response',
    actions: _fieldOps,
  ),
  PermissionRule(
    sourceId: 'environment_user',
    moduleId: 'water_quality',
    actions: _fieldReport,
  ),
  PermissionRule(
    sourceId: 'environment_user',
    moduleId: 'emission',
    actions: _fieldReport,
  ),
  PermissionRule(
    sourceId: 'environment_user',
    moduleId: 'waste',
    actions: _fieldOps,
  ),
  PermissionRule(
    sourceId: 'environment_user',
    moduleId: 'reclamation',
    actions: _fieldOps,
  ),
  PermissionRule(
    sourceId: 'environment_user',
    moduleId: 'rainfall',
    actions: _fieldOps,
  ),
  PermissionRule(
    sourceId: 'environment_user',
    moduleId: 'sediment_pond',
    actions: _fieldOps,
  ),
  PermissionRule(
    sourceId: 'finance_user',
    moduleId: 'purchase_request',
    actions: _financeOps,
  ),
  PermissionRule(
    sourceId: 'finance_user',
    moduleId: 'budget',
    actions: {
      PermissionAction.view,
      PermissionAction.edit,
      PermissionAction.approve,
      PermissionAction.export,
    },
  ),
  PermissionRule(
    sourceId: 'finance_user',
    moduleId: 'vendor',
    actions: _fieldReport,
  ),
  PermissionRule(
    sourceId: 'finance_user',
    moduleId: 'invoice',
    actions: _financeOps,
  ),
  PermissionRule(
    sourceId: 'finance_user',
    moduleId: 'approval',
    actions: {
      PermissionAction.view,
      PermissionAction.approve,
      PermissionAction.export,
    },
  ),
  PermissionRule(
    sourceId: 'contractor_user',
    moduleId: 'assigned_work_permit',
    actions: _view,
  ),
  PermissionRule(
    sourceId: 'contractor_user',
    moduleId: 'attendance',
    actions: {PermissionAction.view, PermissionAction.create},
  ),
  PermissionRule(
    sourceId: 'contractor_user',
    moduleId: 'training',
    actions: _view,
  ),
  PermissionRule(
    sourceId: 'contractor_user',
    moduleId: 'task_report',
    actions: {
      PermissionAction.view,
      PermissionAction.create,
      PermissionAction.edit,
    },
  ),
  PermissionRule(
    sourceId: 'contractor_user',
    moduleId: 'document_upload',
    actions: {PermissionAction.view, PermissionAction.create},
  ),
  PermissionRule(
    sourceId: 'viewer_guest',
    moduleId: 'executive_dashboard',
    actions: _view,
  ),
  PermissionRule(
    sourceId: 'viewer_guest',
    moduleId: 'production_report',
    actions: _view,
  ),
];
