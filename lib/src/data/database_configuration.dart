class ModulePolicyConfig {
  const ModulePolicyConfig({
    required this.moduleId,
    this.enabled = true,
    this.minPermissionLevel = 0,
    this.allowedCompanyIds = const <String>[],
    this.allowedSites = const <String>[],
    this.allowedJobTags = const <String>[],
  });

  final String moduleId;
  final bool enabled;
  final int minPermissionLevel;
  final List<String> allowedCompanyIds;
  final List<String> allowedSites;
  final List<String> allowedJobTags;
}

class RoleAlertPreset {
  const RoleAlertPreset({required this.roleId, required this.alerts});

  final String roleId;
  final List<String> alerts;
}

const databaseConfigVersion = 'mock-db-v1.4.0';

const modulePolicyConfigs = <ModulePolicyConfig>[
  ModulePolicyConfig(moduleId: '*', enabled: true, minPermissionLevel: 1),
  ModulePolicyConfig(
    moduleId: 'stockpile',
    minPermissionLevel: 35,
    allowedCompanyIds: ['borneo_logistics', 'iapps_mining_group'],
  ),
  ModulePolicyConfig(
    moduleId: 'fleet',
    minPermissionLevel: 35,
    allowedCompanyIds: ['borneo_logistics', 'iapps_mining_group'],
  ),
  ModulePolicyConfig(
    moduleId: 'executive_dashboard',
    minPermissionLevel: 70,
    allowedCompanyIds: ['iapps_mining_group', 'archipelago_energy'],
    allowedSites: ['Head Office', 'North Pit', 'Port'],
    allowedJobTags: ['chief', 'executive', 'manager', 'director'],
  ),
  ModulePolicyConfig(
    moduleId: 'mine',
    minPermissionLevel: 40,
    allowedSites: ['North Pit', 'South Pit'],
    allowedJobTags: ['mine', 'supervisor', 'engineer'],
  ),
  ModulePolicyConfig(
    moduleId: 'dispatch',
    minPermissionLevel: 40,
    allowedSites: ['North Pit', 'South Pit'],
    allowedJobTags: ['dispatch', 'mine', 'supervisor'],
  ),
  ModulePolicyConfig(
    moduleId: 'gate_scan',
    minPermissionLevel: 35,
    allowedSites: ['Main Gate', 'Port Gate'],
    allowedJobTags: ['security', 'gate', 'officer'],
  ),
  ModulePolicyConfig(
    moduleId: 'shipping_document',
    minPermissionLevel: 45,
    allowedSites: ['Port', 'Jetty 1', 'Jetty 2'],
    allowedJobTags: ['port', 'shipping', 'officer'],
  ),
  ModulePolicyConfig(
    moduleId: 'payroll_summary',
    minPermissionLevel: 55,
    allowedCompanyIds: ['archipelago_energy', 'iapps_mining_group'],
    allowedSites: ['Head Office'],
    allowedJobTags: ['hr', 'manager', 'officer'],
  ),
  ModulePolicyConfig(
    moduleId: 'budget',
    minPermissionLevel: 60,
    allowedCompanyIds: ['archipelago_energy', 'iapps_mining_group'],
    allowedSites: ['Head Office'],
    allowedJobTags: ['finance', 'procurement', 'executive', 'chief'],
  ),
  ModulePolicyConfig(
    moduleId: 'audit_trail',
    minPermissionLevel: 70,
    allowedCompanyIds: ['iapps_mining_group', 'archipelago_energy'],
    allowedSites: ['Head Office', 'North Pit', 'Port', 'Main Gate'],
    allowedJobTags: ['admin', 'executive', 'owner', 'manager'],
  ),
  ModulePolicyConfig(
    moduleId: 'system_config',
    minPermissionLevel: 95,
    allowedSites: ['Head Office'],
    allowedJobTags: ['admin', 'owner'],
  ),
  ModulePolicyConfig(
    moduleId: 'assigned_work_permit',
    minPermissionLevel: 10,
    allowedSites: ['Assigned Work Area'],
    allowedJobTags: ['contractor', 'foreman'],
  ),
];

const roleAlertPresets = <RoleAlertPreset>[
  RoleAlertPreset(
    roleId: 'executive',
    alerts: ['Budget approval above threshold', 'Fleet bottleneck route B'],
  ),
  RoleAlertPreset(
    roleId: 'mine_user',
    alerts: ['Shift handover pending', 'Pit wall watchlist updated'],
  ),
  RoleAlertPreset(
    roleId: 'hauling_user',
    alerts: ['Truck queue at ROM', 'Fuel exception detected'],
  ),
  RoleAlertPreset(
    roleId: 'port_user',
    alerts: ['Barge loading checklist delayed', 'Vessel ETA changed +2h'],
  ),
  RoleAlertPreset(
    roleId: 'security_user',
    alerts: ['Denied pass at Main Gate', 'Visitor overstay alert'],
  ),
  RoleAlertPreset(
    roleId: 'hse_user',
    alerts: ['High incident pending verification', 'PTW isolation due'],
  ),
  RoleAlertPreset(
    roleId: 'environment_user',
    alerts: ['Sediment pond turbidity rising', 'Rainfall threshold watch'],
  ),
  RoleAlertPreset(
    roleId: 'contractor_user',
    alerts: ['Permit expires today', 'Upload JSA evidence'],
  ),
];
