import 'package:flutter/material.dart';

import '../data/mock_database.dart';
import '../localization/app_localizations.dart';
import '../models/app_models.dart';
import '../ui/superapp_ui_kit.dart';
import '../ui/superapp_ui_preset.dart';
import '../utils/audit_logger.dart';
import '../utils/permissions.dart';

class CommandShell extends StatefulWidget {
  const CommandShell({
    super.key,
    required this.user,
    required this.language,
    required this.auditLogger,
    required this.onLanguageChanged,
    required this.onUserChanged,
  });

  final UserProfile user;
  final AppLanguage language;
  final AuditLogger auditLogger;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final ValueChanged<UserProfile> onUserChanged;

  @override
  State<CommandShell> createState() => _CommandShellState();
}

class _CommandShellState extends State<CommandShell> {
  int _selectedIndex = 0;
  late PermissionEngine _permissions;

  PermissionEngine get permissions => _permissions;
  AppStrings get text => AppStrings(widget.language);

  @override
  void initState() {
    super.initState();
    _permissions = PermissionEngine(widget.user);
  }

  @override
  void didUpdateWidget(covariant CommandShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.id != widget.user.id) {
      _permissions = PermissionEngine(widget.user);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = _tabs();
    final ui = resolveUiDomainProfile(widget.user);
    if (_selectedIndex >= tabs.length) {
      _selectedIndex = 0;
    }
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: GestureDetector(
          onLongPress: _showUserSwitcher,
          child: Row(
            children: [
              const Icon(Icons.hub_outlined, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(text.appTitle, overflow: TextOverflow.ellipsis),
              ),
              SuperappRoleBadge(
                label: _localizedRole(permissions.role),
                level: widget.user.permissionLevel,
                color: ui.primary,
              ),
            ],
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [ui.shellStart, ui.shellEnd],
          ),
        ),
        child: tabs[_selectedIndex].builder(context),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: [
          for (final tab in tabs)
            NavigationDestination(icon: Icon(tab.icon), label: tab.label),
        ],
      ),
    );
  }

  List<_ShellTab> _tabs() {
    final available = permissions.availableModules();
    final canApprove = available.any(
      (module) => permissions.canApprove(module.id),
    );
    final canExport = available.any(
      (module) => permissions.canExport(module.id),
    );
    return [
      _ShellTab(
        label: text.home,
        icon: Icons.dashboard_outlined,
        builder: (_) => _HomeScreen(
          user: widget.user,
          language: widget.language,
          permissions: permissions,
          auditLogger: widget.auditLogger,
          onChanged: () => setState(() {}),
          onOpenModule: _openModule,
        ),
      ),
      _ShellTab(
        label: text.modules,
        icon: Icons.apps_outlined,
        builder: (_) => _ModulesScreen(
          language: widget.language,
          permissions: permissions,
          onOpenModule: _openModule,
        ),
      ),
      if (canApprove)
        _ShellTab(
          label: text.approvals,
          icon: Icons.verified_outlined,
          builder: (_) => _ApprovalsScreen(
            user: widget.user,
            language: widget.language,
            permissions: permissions,
            auditLogger: widget.auditLogger,
            onChanged: () => setState(() {}),
          ),
        ),
      if (canExport)
        _ShellTab(
          label: text.reports,
          icon: Icons.assessment_outlined,
          builder: (_) => _ReportsScreen(
            language: widget.language,
            permissions: permissions,
          ),
        ),
      if (permissions.canView('audit_trail'))
        _ShellTab(
          label: text.audit,
          icon: Icons.manage_search_outlined,
          builder: (_) => _AuditTrailScreen(
            user: widget.user,
            language: widget.language,
            permissions: permissions,
            auditLogger: widget.auditLogger,
            onChanged: () => setState(() {}),
          ),
        ),
      _ShellTab(
        label: text.profile,
        icon: Icons.person_outline,
        builder: (_) => _ProfileScreen(
          user: widget.user,
          language: widget.language,
          permissions: permissions,
          auditLogger: widget.auditLogger,
          onLanguageChanged: widget.onLanguageChanged,
          onUserSwitcherRequested: _showUserSwitcher,
          onChanged: () => setState(() {}),
        ),
      ),
    ];
  }

  void _openModule(ModuleConfig module) {
    if (module.sensitive) {
      widget.auditLogger.logView(
        user: widget.user,
        permissions: permissions,
        module: module.id,
        entity: _localizedModule(module),
      );
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _ModuleDetailScreen(
          user: widget.user,
          language: widget.language,
          module: module,
          permissions: permissions,
          auditLogger: widget.auditLogger,
          onChanged: () => setState(() {}),
        ),
      ),
    );
  }

  void _showUserSwitcher() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: demoUsers.length,
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final user = demoUsers[index];
            final role = roles.firstWhere((item) => item.id == user.roleId);
            final department = departments.firstWhere(
              (item) => item.id == user.departmentId,
            );
            final company = companies.firstWhere(
              (item) => item.id == user.companyId,
            );
            return ListTile(
              leading: CircleAvatar(child: Text(user.name[0])),
              title: Text(user.jobPosition),
              subtitle: Text(
                '${text.name(en: role.nameEn, id: role.nameId)} • '
                '${text.name(en: department.nameEn, id: department.nameId)} • '
                '${text.name(en: company.nameEn, id: company.nameId)}',
              ),
              trailing: user.id == widget.user.id
                  ? const Icon(Icons.check_circle)
                  : null,
              onTap: () {
                Navigator.of(context).pop();
                widget.onUserChanged(user);
                setState(() => _selectedIndex = 0);
              },
            );
          },
        );
      },
    );
  }

  String _localizedRole(Role role) {
    return text.name(en: role.nameEn, id: role.nameId);
  }

  String _localizedModule(ModuleConfig module) {
    return text.name(en: module.nameEn, id: module.nameId);
  }
}

class _HomeScreen extends StatelessWidget {
  const _HomeScreen({
    required this.user,
    required this.language,
    required this.permissions,
    required this.auditLogger,
    required this.onChanged,
    required this.onOpenModule,
  });

  final UserProfile user;
  final AppLanguage language;
  final PermissionEngine permissions;
  final AuditLogger auditLogger;
  final VoidCallback onChanged;
  final ValueChanged<ModuleConfig> onOpenModule;

  AppStrings get text => AppStrings(language);

  @override
  Widget build(BuildContext context) {
    final ui = resolveUiDomainProfile(user);
    final home = _homeConfig(permissions.role.homeType);
    final allowedModules = permissions.availableModules();
    final primaryModules = allowedModules.take(6).toList();
    final moduleById = <String, ModuleConfig>{
      for (final module in allowedModules) module.id: module,
    };
    final dynamicMenus = permissions.availableMenuItems().take(8).toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SuperappCommandHeader(
          title: home.title,
          subtitle: '${user.jobPosition} • ${_localizedDepartment()}',
          badge: '${ui.brandLabel} • ${text.dynamicAccess}',
          icon: home.icon,
          color: Color.alphaBlend(
            ui.primary.withValues(alpha: 0.38),
            home.color,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: MediaQuery.sizeOf(context).width > 720 ? 4 : 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.35,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final metric in home.metrics)
              SuperappMetricCard(
                label: metric.label,
                value: metric.value,
                caption: metric.caption,
                color: home.color,
              ),
          ],
        ),
        const SizedBox(height: 16),
        SuperappSectionTitle(
          title: home.focusTitle,
          trailing: '${allowedModules.length} ${text.modules}',
        ),
        const SizedBox(height: 10),
        for (final module in primaryModules) ...[
          _ModuleTile(
            module: module,
            language: language,
            permissions: permissions,
            onTap: () => onOpenModule(module),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 4),
        SuperappSectionTitle(
          title: text.name(en: 'Dynamic Quick Commands', id: 'Perintah Cepat'),
          trailing: '${dynamicMenus.length} menu',
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final menu in dynamicMenus)
              ActionChip(
                avatar: const Icon(Icons.bolt_outlined, size: 16),
                label: Text(_localizedMenu(menu)),
                onPressed: () {
                  final module = moduleById[menu.moduleId];
                  if (module != null) {
                    onOpenModule(module);
                  }
                },
              ),
          ],
        ),
        const SizedBox(height: 8),
        _AlertsPanel(language: language, permissions: permissions),
      ],
    );
  }

  _HomeConfig _homeConfig(String homeType) {
    switch (homeType) {
      case 'admin_command':
        return _HomeConfig(
          title: text.name(
            en: 'Admin Command Center',
            id: 'Pusat Komando Admin',
          ),
          focusTitle: text.name(en: 'Control Surface', id: 'Area Kontrol'),
          icon: Icons.admin_panel_settings_outlined,
          color: const Color(0xFF22D3EE),
          metrics: [
            _Metric(
              text.name(en: 'Users', id: 'User'),
              '10',
              'active profiles',
            ),
            _Metric(
              text.name(en: 'Roles', id: 'Role'),
              '${roles.length}',
              'configured',
            ),
            _Metric(
              text.name(en: 'Audit Events', id: 'Event Audit'),
              '${auditLogger.logs.length}',
              'immutable',
            ),
            _Metric(
              text.name(en: 'Pending Sync', id: 'Pending Sync'),
              '${auditLogger.pendingCount}',
              'offline queue',
            ),
          ],
        );
      case 'executive_insight':
        return _HomeConfig(
          title: 'Executive Insight',
          focusTitle: text.name(
            en: 'KPI, Risk, Bottleneck, Approval',
            id: 'KPI, Risiko, Bottleneck, Approval',
          ),
          icon: Icons.insights_outlined,
          color: const Color(0xFFF59E0B),
          metrics: [
            _Metric('Production', '92%', 'daily target'),
            _Metric('Critical Risk', '4', 'needs attention'),
            _Metric('Approvals', '7', 'waiting'),
            _Metric('Fleet Delay', '11%', 'route variance'),
          ],
        );
      case 'mine_operation':
        return _HomeConfig(
          title: 'Mine Operation',
          focusTitle: text.name(
            en: 'Production, Pit, Equipment, Dispatch',
            id: 'Produksi, Pit, Alat, Dispatch',
          ),
          icon: Icons.terrain_outlined,
          color: const Color(0xFF34D399),
          metrics: [
            _Metric('OB', '48k', 'bcm this shift'),
            _Metric('Coal', '12.4k', 'tons'),
            _Metric('Pit Ready', '86%', 'bench status'),
            _Metric('Equipment', '31/36', 'available'),
          ],
        );
      case 'hauling_command':
        return _HomeConfig(
          title: 'Hauling Command',
          focusTitle: text.name(
            en: 'Fleet, Cycle Time, Route, Fuel',
            id: 'Fleet, Cycle Time, Rute, Fuel',
          ),
          icon: Icons.local_shipping_outlined,
          color: const Color(0xFF60A5FA),
          metrics: [
            _Metric('Active Trucks', '42', 'in circuit'),
            _Metric('Cycle Time', '37m', 'avg route A'),
            _Metric('Queue', '6', 'at ROM'),
            _Metric('Fuel Alert', '2', 'exceptions'),
          ],
        );
      case 'port_command':
        return _HomeConfig(
          title: 'Port Command',
          focusTitle: text.name(
            en: 'Stockpile, Jetty, Vessel, Documents',
            id: 'Stockpile, Jetty, Vessel, Dokumen',
          ),
          icon: Icons.anchor_outlined,
          color: const Color(0xFF2DD4BF),
          metrics: [
            _Metric('Stockpile', '186k', 'tons ready'),
            _Metric('Barge Queue', '5', 'waiting'),
            _Metric('Vessel ETA', '14h', 'next arrival'),
            _Metric('Checklist', '83%', 'loading'),
          ],
        );
      case 'hr_people':
        return _HomeConfig(
          title: 'People Operations',
          focusTitle: text.name(
            en: 'Attendance, Roster, Leave, Training',
            id: 'Absensi, Roster, Cuti, Training',
          ),
          icon: Icons.groups_outlined,
          color: const Color(0xFFA78BFA),
          metrics: [
            _Metric('Attendance', '96%', 'today'),
            _Metric('Leave', '12', 'requests'),
            _Metric('Training', '41', 'expiring'),
            _Metric('Roster Gap', '3', 'positions'),
          ],
        );
      case 'gate_control':
        return _HomeConfig(
          title: 'Gate Control',
          focusTitle: text.name(
            en: 'Gate Activity, Visitor, Patrol, Incident',
            id: 'Aktivitas Gate, Tamu, Patroli, Insiden',
          ),
          icon: Icons.qr_code_scanner_outlined,
          color: const Color(0xFF38BDF8),
          metrics: [
            _Metric('Scans', '318', 'today'),
            _Metric('Visitors', '26', 'onsite'),
            _Metric('Patrol', '7/9', 'checkpoints'),
            _Metric('Denied', '4', 'access events'),
          ],
        );
      case 'safety_command':
        return _HomeConfig(
          title: 'Safety Command',
          focusTitle: text.name(
            en: 'Incident, Inspection, Permit, Safety Score',
            id: 'Insiden, Inspeksi, Permit, Skor Safety',
          ),
          icon: Icons.health_and_safety_outlined,
          color: const Color(0xFFF87171),
          metrics: [
            _Metric('Safety Score', '91', 'site index'),
            _Metric('Open PTW', '18', 'permits'),
            _Metric('Findings', '9', 'unclosed'),
            _Metric('Incidents', '2', 'new'),
          ],
        );
      case 'environment_monitoring':
        return _HomeConfig(
          title: 'Environment Monitoring',
          focusTitle: text.name(
            en: 'Water, Emission, Waste, Reclamation',
            id: 'Air, Emisi, Limbah, Reklamasi',
          ),
          icon: Icons.eco_outlined,
          color: const Color(0xFF86EFAC),
          metrics: [
            _Metric('Water pH', '7.2', 'avg'),
            _Metric('Emission', 'OK', 'limits'),
            _Metric('Waste', '14t', 'manifested'),
            _Metric('Rainfall', '22mm', 'today'),
          ],
        );
      case 'contractor_task':
        return _HomeConfig(
          title: 'My Permit & Task',
          focusTitle: text.name(
            en: 'Assigned Permit, Attendance, Induction, Report',
            id: 'Permit, Absensi, Induction, Laporan',
          ),
          icon: Icons.assignment_ind_outlined,
          color: const Color(0xFFEAB308),
          metrics: [
            _Metric('Permit', 'Valid', 'until 18:00'),
            _Metric('Task', '3', 'assigned'),
            _Metric('Attendance', 'In', 'gate status'),
            _Metric('Induction', '21d', 'remaining'),
          ],
        );
      case 'finance_workflow':
        return _HomeConfig(
          title: 'Finance Procurement Flow',
          focusTitle: text.name(
            en: 'PR, Budget, Vendor, Invoice, Approval',
            id: 'PR, Budget, Vendor, Invoice, Approval',
          ),
          icon: Icons.account_balance_wallet_outlined,
          color: const Color(0xFFFB7185),
          metrics: [
            _Metric('PR Queue', '19', 'awaiting review'),
            _Metric('Invoice Due', '7', 'critical'),
            _Metric('Budget Used', '74%', 'monthly'),
            _Metric('Vendor SLA', '93%', 'on-time'),
          ],
        );
      default:
        return _HomeConfig(
          title: text.name(en: 'Viewer Dashboard', id: 'Dashboard Viewer'),
          focusTitle: text.name(
            en: 'Selected Read-only Views',
            id: 'Tampilan Terpilih Read-only',
          ),
          icon: Icons.visibility_outlined,
          color: const Color(0xFF94A3B8),
          metrics: [
            _Metric('Dashboards', '2', 'visible'),
            _Metric('Actions', '0', 'read-only'),
            _Metric('Exports', '0', 'disabled'),
            _Metric('Alerts', '3', 'visible'),
          ],
        );
    }
  }

  String _localizedDepartment() {
    return text.name(
      en: permissions.department.nameEn,
      id: permissions.department.nameId,
    );
  }

  String _localizedMenu(MenuItemConfig menu) {
    return text.name(en: menu.labelEn, id: menu.labelId);
  }
}

class _ModulesScreen extends StatelessWidget {
  const _ModulesScreen({
    required this.language,
    required this.permissions,
    required this.onOpenModule,
  });

  final AppLanguage language;
  final PermissionEngine permissions;
  final ValueChanged<ModuleConfig> onOpenModule;

  @override
  Widget build(BuildContext context) {
    final text = AppStrings(language);
    final allowed = permissions.availableModules();
    final grouped = <String, List<ModuleConfig>>{};
    for (final module in allowed) {
      grouped.putIfAbsent(module.departmentId, () => []).add(module);
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SuperappCommandHeader(
          title: text.modules,
          subtitle: '${text.dynamicAccess} • ${allowed.length} visible modules',
          badge: text.name(
            en: permissions.role.nameEn,
            id: permissions.role.nameId,
          ),
          icon: Icons.apps_outlined,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 16),
        for (final entry in grouped.entries) ...[
          SuperappSectionTitle(title: _departmentLabel(text, entry.key)),
          const SizedBox(height: 10),
          for (final module in entry.value) ...[
            _ModuleTile(
              module: module,
              language: language,
              permissions: permissions,
              onTap: () => onOpenModule(module),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _ModuleDetailScreen extends StatelessWidget {
  const _ModuleDetailScreen({
    required this.user,
    required this.language,
    required this.module,
    required this.permissions,
    required this.auditLogger,
    required this.onChanged,
  });

  final UserProfile user;
  final AppLanguage language;
  final ModuleConfig module;
  final PermissionEngine permissions;
  final AuditLogger auditLogger;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final text = AppStrings(language);
    final moduleName = text.name(en: module.nameEn, id: module.nameId);
    final actions = permissions.actionsFor(module.id);
    final sensitiveAllowed = permissions.canAccessSensitive(module);
    return Scaffold(
      appBar: AppBar(title: Text(moduleName)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SuperappCommandHeader(
            title: moduleName,
            subtitle: text.name(en: module.summaryEn, id: module.summaryId),
            badge: _departmentLabel(text, module.departmentId),
            icon: _moduleIcon(module.iconKey),
            color: module.critical
                ? const Color(0xFFF87171)
                : Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final action in actions)
                Chip(
                  avatar: Icon(_actionIcon(action), size: 16),
                  label: Text(action.key),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (module.sensitive && !sensitiveAllowed)
            SuperappAccessNotice(message: text.noAccess)
          else
            _OperationalPanel(module: module, language: language),
          const SizedBox(height: 16),
          SuperappSectionTitle(
            title: text.name(en: 'Allowed Actions', id: 'Aksi Diizinkan'),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              if (permissions.canCreate(module.id))
                _ActionButton(
                  icon: Icons.add_circle_outline,
                  label: text.name(en: 'Create', id: 'Tambah'),
                  onPressed: () {
                    auditLogger.logCreate(
                      user: user,
                      permissions: permissions,
                      module: module.id,
                      entity: moduleName,
                      newValue: {'status': 'created', 'module': module.id},
                    );
                    onChanged();
                    _snack(
                      context,
                      text.name(
                        en: 'Create audited',
                        id: 'Tambah tercatat audit',
                      ),
                    );
                  },
                ),
              if (permissions.canEdit(module.id))
                _ActionButton(
                  icon: Icons.edit_outlined,
                  label: text.name(en: 'Edit', id: 'Ubah'),
                  onPressed: () {
                    auditLogger.logUpdate(
                      user: user,
                      permissions: permissions,
                      module: module.id,
                      entity: moduleName,
                      oldValue: const {'status': 'draft'},
                      newValue: const {'status': 'updated'},
                    );
                    onChanged();
                    _snack(
                      context,
                      text.name(en: 'Edit audited', id: 'Ubah tercatat audit'),
                    );
                  },
                ),
              if (permissions.canDelete(module.id))
                _ActionButton(
                  icon: Icons.delete_outline,
                  label: text.name(en: 'Delete', id: 'Hapus'),
                  danger: true,
                  onPressed: () {
                    auditLogger.logDelete(
                      user: user,
                      permissions: permissions,
                      module: module.id,
                      entity: moduleName,
                      oldValue: const {'status': 'active'},
                    );
                    onChanged();
                    _snack(
                      context,
                      text.name(
                        en: 'Delete audited',
                        id: 'Hapus tercatat audit',
                      ),
                    );
                  },
                ),
              if (permissions.canApprove(module.id))
                _ActionButton(
                  icon: Icons.verified_outlined,
                  label: text.name(en: 'Approve', id: 'Approve'),
                  onPressed: () {
                    auditLogger.logApproval(
                      user: user,
                      permissions: permissions,
                      module: module.id,
                      entity: moduleName,
                      decision: 'approved',
                    );
                    onChanged();
                    _snack(
                      context,
                      text.name(
                        en: 'Approval audited',
                        id: 'Approval tercatat audit',
                      ),
                    );
                  },
                ),
              if (permissions.canExport(module.id))
                _ActionButton(
                  icon: Icons.file_download_outlined,
                  label: text.export,
                  onPressed: () {
                    auditLogger.logAudit(
                      user: user,
                      permissions: permissions,
                      actionType: 'export_report',
                      module: module.id,
                      screenName: moduleName,
                      entityType: 'report',
                      entityId: 'report-${module.id}',
                      description: 'Report export requested from $moduleName.',
                    );
                    onChanged();
                    _snack(
                      context,
                      text.name(
                        en: 'Export audited',
                        id: 'Export tercatat audit',
                      ),
                    );
                  },
                ),
              if (permissions.canConfigure(module.id))
                _ActionButton(
                  icon: Icons.tune_outlined,
                  label: text.name(en: 'Configure', id: 'Konfigurasi'),
                  onPressed: () {
                    auditLogger.logAudit(
                      user: user,
                      permissions: permissions,
                      actionType: 'change_permission',
                      module: module.id,
                      screenName: moduleName,
                      entityType: 'module_config',
                      entityId: module.id,
                      oldValue: const {'enabled': true},
                      newValue: const {'enabled': true, 'checked': true},
                      description: 'Module configuration reviewed.',
                    );
                    onChanged();
                    _snack(
                      context,
                      text.name(
                        en: 'Configuration audited',
                        id: 'Konfigurasi tercatat audit',
                      ),
                    );
                  },
                ),
              if (module.id == 'gate_scan' && permissions.canCreate(module.id))
                _ActionButton(
                  icon: Icons.qr_code_scanner_outlined,
                  label: text.name(en: 'Scan QR / ID', id: 'Scan QR / ID'),
                  onPressed: () {
                    auditLogger.logSecurityEvent(
                      user: user,
                      permissions: permissions,
                      event: 'scan_qr',
                    );
                    onChanged();
                    _snack(
                      context,
                      text.name(
                        en: 'QR scan audited',
                        id: 'Scan QR tercatat audit',
                      ),
                    );
                  },
                ),
              if (module.id == 'incident_report' &&
                  permissions.canCreate(module.id))
                _ActionButton(
                  icon: Icons.report_problem_outlined,
                  label: text.name(en: 'Submit Incident', id: 'Submit Insiden'),
                  onPressed: () {
                    auditLogger.logAudit(
                      user: user,
                      permissions: permissions,
                      actionType: 'submit_incident',
                      module: module.id,
                      screenName: moduleName,
                      entityType: 'incident',
                      entityId: 'INC-${DateTime.now().millisecondsSinceEpoch}',
                      newValue: const {'status': 'Submitted'},
                      description: 'Incident report submitted.',
                    );
                    onChanged();
                    _snack(
                      context,
                      text.name(
                        en: 'Incident audited',
                        id: 'Insiden tercatat audit',
                      ),
                    );
                  },
                ),
              if (module.id == 'safety_inspection' &&
                  permissions.canCreate(module.id))
                _ActionButton(
                  icon: Icons.fact_check_outlined,
                  label: text.name(
                    en: 'Submit Inspection',
                    id: 'Submit Inspeksi',
                  ),
                  onPressed: () {
                    auditLogger.logAudit(
                      user: user,
                      permissions: permissions,
                      actionType: 'submit_inspection',
                      module: module.id,
                      screenName: moduleName,
                      entityType: 'inspection',
                      entityId: 'INS-${DateTime.now().millisecondsSinceEpoch}',
                      newValue: const {'status': 'Submitted'},
                      description: 'Safety inspection submitted.',
                    );
                    onChanged();
                    _snack(
                      context,
                      text.name(
                        en: 'Inspection audited',
                        id: 'Inspeksi tercatat audit',
                      ),
                    );
                  },
                ),
              if (module.id == 'document_upload' &&
                  permissions.canCreate(module.id))
                _ActionButton(
                  icon: Icons.upload_file_outlined,
                  label: text.name(en: 'Upload Document', id: 'Upload Dokumen'),
                  onPressed: () {
                    auditLogger.logAudit(
                      user: user,
                      permissions: permissions,
                      actionType: 'upload_document',
                      module: module.id,
                      screenName: moduleName,
                      entityType: 'document',
                      entityId: 'DOC-${DateTime.now().millisecondsSinceEpoch}',
                      newValue: const {'status': 'Uploaded'},
                      description: 'Document uploaded from mobile app.',
                    );
                    onChanged();
                    _snack(
                      context,
                      text.name(
                        en: 'Upload audited',
                        id: 'Upload tercatat audit',
                      ),
                    );
                  },
                ),
              if ((module.id == 'shipping_document' ||
                      module.id == 'task_report') &&
                  permissions.canView(module.id))
                _ActionButton(
                  icon: Icons.download_outlined,
                  label: text.name(
                    en: 'Download Document',
                    id: 'Unduh Dokumen',
                  ),
                  onPressed: () {
                    auditLogger.logAudit(
                      user: user,
                      permissions: permissions,
                      actionType: 'download_document',
                      module: module.id,
                      screenName: moduleName,
                      entityType: 'document',
                      entityId: 'DOC-DOWNLOAD',
                      description: 'Document downloaded from module view.',
                    );
                    onChanged();
                    _snack(
                      context,
                      text.name(
                        en: 'Download audited',
                        id: 'Unduh tercatat audit',
                      ),
                    );
                  },
                ),
              if (module.id == 'system_config' &&
                  permissions.canConfigure(module.id))
                _ActionButton(
                  icon: Icons.manage_accounts_outlined,
                  label: text.name(
                    en: 'Change Role Mapping',
                    id: 'Ubah Mapping Role',
                  ),
                  onPressed: () {
                    auditLogger.logAudit(
                      user: user,
                      permissions: permissions,
                      actionType: 'change_role',
                      module: module.id,
                      screenName: moduleName,
                      entityType: 'role_mapping',
                      entityId: 'role-map-001',
                      oldValue: const {'role': 'viewer_guest'},
                      newValue: const {'role': 'contractor_user'},
                      description: 'Role mapping updated from system config.',
                    );
                    onChanged();
                  },
                ),
              if (module.id == 'system_config' &&
                  permissions.canConfigure(module.id))
                _ActionButton(
                  icon: Icons.schema_outlined,
                  label: text.name(
                    en: 'Change Approval Matrix',
                    id: 'Ubah Approval Matrix',
                  ),
                  onPressed: () {
                    auditLogger.logAudit(
                      user: user,
                      permissions: permissions,
                      actionType: 'change_approval_matrix',
                      module: module.id,
                      screenName: moduleName,
                      entityType: 'approval_matrix',
                      entityId: 'ap_high_pr',
                      oldValue: const {'minPermissionLevel': 55},
                      newValue: const {'minPermissionLevel': 60},
                      description: 'Approval matrix threshold changed.',
                    );
                    onChanged();
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ApprovalsScreen extends StatelessWidget {
  const _ApprovalsScreen({
    required this.user,
    required this.language,
    required this.permissions,
    required this.auditLogger,
    required this.onChanged,
  });

  final UserProfile user;
  final AppLanguage language;
  final PermissionEngine permissions;
  final AuditLogger auditLogger;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final text = AppStrings(language);
    final rules = permissions.availableApprovalRules();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SuperappCommandHeader(
          title: text.approvals,
          subtitle: text.name(
            en: 'Database-driven approval matrix',
            id: 'Approval matrix dari database',
          ),
          badge: '${rules.length} rules',
          icon: Icons.verified_outlined,
          color: const Color(0xFFF59E0B),
        ),
        const SizedBox(height: 16),
        if (rules.isEmpty)
          SuperappAccessNotice(message: text.noAccess)
        else
          for (final rule in rules) ...[
            _ApprovalCard(
              rule: rule,
              language: language,
              onApprove: () {
                auditLogger.logApproval(
                  user: user,
                  permissions: permissions,
                  module: rule.moduleId,
                  entity: rule.id,
                  decision: 'approved',
                );
                onChanged();
                _snack(
                  context,
                  text.name(
                    en: 'Approval audited',
                    id: 'Approval tercatat audit',
                  ),
                );
              },
              onReject: () {
                auditLogger.logApproval(
                  user: user,
                  permissions: permissions,
                  module: rule.moduleId,
                  entity: rule.id,
                  decision: 'rejected',
                );
                onChanged();
                _snack(
                  context,
                  text.name(
                    en: 'Rejection audited',
                    id: 'Reject tercatat audit',
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _ReportsScreen extends StatelessWidget {
  const _ReportsScreen({required this.language, required this.permissions});

  final AppLanguage language;
  final PermissionEngine permissions;

  @override
  Widget build(BuildContext context) {
    final text = AppStrings(language);
    final exportable = permissions
        .availableModules()
        .where((module) => permissions.canExport(module.id))
        .toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SuperappCommandHeader(
          title: text.reports,
          subtitle: text.name(
            en: 'Only export-enabled modules appear here',
            id: 'Hanya modul dengan izin export muncul di sini',
          ),
          badge: '${exportable.length} export',
          icon: Icons.assessment_outlined,
          color: const Color(0xFF22D3EE),
        ),
        const SizedBox(height: 16),
        for (final module in exportable) ...[
          _ModuleTile(
            module: module,
            language: language,
            permissions: permissions,
            trailing: const Icon(Icons.file_download_outlined),
            onTap: () {},
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _ProfileScreen extends StatelessWidget {
  const _ProfileScreen({
    required this.user,
    required this.language,
    required this.permissions,
    required this.auditLogger,
    required this.onLanguageChanged,
    required this.onUserSwitcherRequested,
    required this.onChanged,
  });

  final UserProfile user;
  final AppLanguage language;
  final PermissionEngine permissions;
  final AuditLogger auditLogger;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final VoidCallback onUserSwitcherRequested;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final text = AppStrings(language);
    final allowedModules = permissions.availableModules();
    final actionCount = allowedModules.fold<int>(
      0,
      (sum, module) => sum + permissions.actionsFor(module.id).length,
    );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GestureDetector(
          onLongPress: onUserSwitcherRequested,
          child: SuperappCommandHeader(
            title: user.name,
            subtitle:
                '${user.jobPosition} • ${user.siteLocation} • ${_localizedCompany(text)}',
            badge: text.name(
              en: permissions.role.nameEn,
              id: permissions.role.nameId,
            ),
            icon: Icons.person_outline,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 16),
        SegmentedButton<AppLanguage>(
          segments: const [
            ButtonSegment(value: AppLanguage.id, label: Text('Indonesia')),
            ButtonSegment(value: AppLanguage.en, label: Text('English')),
          ],
          selected: {language},
          onSelectionChanged: (value) => onLanguageChanged(value.first),
        ),
        const SizedBox(height: 16),
        Card(
          child: SwitchListTile(
            value: auditLogger.isOnline,
            title: Text(auditLogger.isOnline ? text.online : text.offline),
            subtitle: Text('${auditLogger.pendingCount} ${text.pendingSync}'),
            secondary: Icon(
              auditLogger.isOnline
                  ? Icons.cloud_done_outlined
                  : Icons.cloud_off_outlined,
            ),
            onChanged: (value) {
              auditLogger.isOnline = value;
              if (value && auditLogger.pendingCount > 0) {
                auditLogger.syncPending(user: user, permissions: permissions);
              }
              onChanged();
            },
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text.dynamicAccess,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                _InfoRow(
                  label: text.department,
                  value: text.name(
                    en: permissions.department.nameEn,
                    id: permissions.department.nameId,
                  ),
                ),
                _InfoRow(label: 'Company', value: _localizedCompany(text)),
                _InfoRow(
                  label: 'Permission Level',
                  value: '${user.permissionLevel}',
                ),
                _InfoRow(
                  label: 'Visible Modules',
                  value: '${allowedModules.length}',
                ),
                _InfoRow(label: 'Allowed Commands', value: '$actionCount'),
                _InfoRow(
                  label: 'Site Access',
                  value: user.siteAccess.join(', '),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: ListTile(
            leading: const Icon(Icons.developer_mode_outlined),
            title: Text(
              text.name(en: 'Demo user switcher', id: 'Demo user switcher'),
            ),
            subtitle: Text(text.hiddenSwitcherHint),
            onTap: onUserSwitcherRequested,
          ),
        ),
      ],
    );
  }

  String _localizedCompany(AppStrings text) {
    final company = companies.firstWhere((item) => item.id == user.companyId);
    return text.name(en: company.nameEn, id: company.nameId);
  }
}

class _AuditTrailScreen extends StatefulWidget {
  const _AuditTrailScreen({
    required this.user,
    required this.language,
    required this.permissions,
    required this.auditLogger,
    required this.onChanged,
  });

  final UserProfile user;
  final AppLanguage language;
  final PermissionEngine permissions;
  final AuditLogger auditLogger;
  final VoidCallback onChanged;

  @override
  State<_AuditTrailScreen> createState() => _AuditTrailScreenState();
}

class _AuditTrailScreenState extends State<_AuditTrailScreen> {
  String _query = '';
  String _company = 'all';
  String _department = 'all';
  String _module = 'all';
  String _action = 'all';
  String _status = 'all';
  String _date = 'all';

  @override
  Widget build(BuildContext context) {
    final text = AppStrings(widget.language);
    if (!widget.permissions.canView('audit_trail')) {
      return SuperappAccessNotice(message: text.noAccess);
    }
    final visibleLogs = _filteredLogs();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SuperappCommandHeader(
          title: text.name(en: 'System Audit Trail', id: 'Jejak Audit Sistem'),
          subtitle: text.immutableAudit,
          badge: '${visibleLogs.length} events',
          icon: Icons.manage_search_outlined,
          color: const Color(0xFF22D3EE),
        ),
        const SizedBox(height: 16),
        TextField(
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            labelText: '${text.search} user / description',
          ),
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _FilterDropDown(
              label: 'Company',
              value: _company,
              values: _values(
                widget.auditLogger.logs.map(
                  (item) => _companyNameForAudit(item.userId),
                ),
              ),
              onChanged: (value) => setState(() => _company = value),
            ),
            _FilterDropDown(
              label: text.department,
              value: _department,
              values: _values(
                widget.auditLogger.logs.map((item) => item.department),
              ),
              onChanged: (value) => setState(() => _department = value),
            ),
            _FilterDropDown(
              label: text.module,
              value: _module,
              values: _values(
                widget.auditLogger.logs.map((item) => item.module),
              ),
              onChanged: (value) => setState(() => _module = value),
            ),
            _FilterDropDown(
              label: text.action,
              value: _action,
              values: _values(
                widget.auditLogger.logs.map((item) => item.actionType),
              ),
              onChanged: (value) => setState(() => _action = value),
            ),
            _FilterDropDown(
              label: text.status,
              value: _status,
              values: _values(
                widget.auditLogger.logs.map((item) => item.status),
              ),
              onChanged: (value) => setState(() => _status = value),
            ),
            _FilterDropDown(
              label: text.date,
              value: _date,
              values: const ['all', '24h', '7d', '30d'],
              onChanged: (value) => setState(() => _date = value),
            ),
            if (widget.permissions.canExport('audit_trail'))
              FilledButton.icon(
                onPressed: () {
                  widget.auditLogger.logAudit(
                    user: widget.user,
                    permissions: widget.permissions,
                    actionType: 'export_report',
                    module: 'audit_trail',
                    screenName: 'System Audit Trail',
                    entityType: 'audit_export',
                    entityId: 'audit-export',
                    description: 'Audit trail export requested.',
                  );
                  widget.onChanged();
                  _snack(
                    context,
                    text.name(
                      en: 'Audit export logged',
                      id: 'Export audit tercatat',
                    ),
                  );
                },
                icon: const Icon(Icons.file_download_outlined),
                label: Text(text.export),
              ),
          ],
        ),
        const SizedBox(height: 16),
        for (final log in visibleLogs) ...[
          _AuditTimelineCard(log: log, onTap: () => _showAuditDetail(log)),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  List<AuditLogEntry> _filteredLogs() {
    final allLogs = widget.auditLogger.logs.where((log) {
      final logCompany = _companyForAudit(log.userId);
      final sameCompany = logCompany.id == widget.permissions.company.id;
      if (widget.permissions.role.id != 'super_admin' && !sameCompany) {
        return false;
      }
      if (widget.permissions.role.id != 'super_admin' &&
          widget.permissions.department.id != 'all' &&
          log.department != widget.permissions.department.nameEn) {
        return false;
      }
      return true;
    });
    return allLogs.where((log) {
      final query = _query.trim().toLowerCase();
      final logCompanyName = _companyNameForAudit(log.userId);
      final matchesQuery =
          query.isEmpty ||
          log.userName.toLowerCase().contains(query) ||
          log.description.toLowerCase().contains(query) ||
          logCompanyName.toLowerCase().contains(query);
      final matchesCompany = _company == 'all' || logCompanyName == _company;
      final matchesDepartment =
          _department == 'all' || log.department == _department;
      final matchesModule = _module == 'all' || log.module == _module;
      final matchesAction = _action == 'all' || log.actionType == _action;
      final matchesStatus = _status == 'all' || log.status == _status;
      final now = DateTime.now();
      final matchesDate = switch (_date) {
        '24h' => log.timestamp.isAfter(now.subtract(const Duration(hours: 24))),
        '7d' => log.timestamp.isAfter(now.subtract(const Duration(days: 7))),
        '30d' => log.timestamp.isAfter(now.subtract(const Duration(days: 30))),
        _ => true,
      };
      return matchesQuery &&
          matchesCompany &&
          matchesDepartment &&
          matchesModule &&
          matchesAction &&
          matchesStatus &&
          matchesDate;
    }).toList();
  }

  List<String> _values(Iterable<String> input) {
    return ['all', ...input.toSet().toList()..sort()];
  }

  Company _companyForAudit(String userId) {
    for (final user in demoUsers) {
      if (user.id == userId) {
        return companies.firstWhere((item) => item.id == user.companyId);
      }
    }
    return companies.first;
  }

  String _companyNameForAudit(String userId) {
    final company = _companyForAudit(userId);
    return company.nameEn;
  }

  void _showAuditDetail(AuditLogEntry log) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Text(log.actionType, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(log.description),
            const SizedBox(height: 16),
            _InfoRow(label: 'audit_id', value: log.auditId),
            _InfoRow(label: 'user', value: '${log.userName} (${log.userId})'),
            _InfoRow(label: 'role', value: log.role),
            _InfoRow(label: 'department', value: log.department),
            _InfoRow(label: 'module', value: log.module),
            _InfoRow(label: 'screen', value: log.screenName),
            _InfoRow(
              label: 'entity',
              value: '${log.entityType} / ${log.entityId}',
            ),
            _InfoRow(
              label: 'timestamp',
              value: log.timestamp.toIso8601String(),
            ),
            _InfoRow(
              label: 'device',
              value: '${log.deviceName} / ${log.deviceId}',
            ),
            _InfoRow(label: 'ip', value: log.ipAddress),
            _InfoRow(label: 'gps', value: log.gpsLocation),
            _InfoRow(label: 'site', value: log.siteLocation),
            _InfoRow(label: 'status', value: log.status),
            if (log.failureReason.isNotEmpty)
              _InfoRow(label: 'failure_reason', value: log.failureReason),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: _ValueCompareCard(
                    title: 'Before',
                    value: log.oldValue,
                    color: const Color(0xFFF59E0B),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ValueCompareCard(
                    title: 'After',
                    value: log.newValue,
                    color: const Color(0xFF34D399),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _AlertsPanel extends StatelessWidget {
  const _AlertsPanel({required this.language, required this.permissions});

  final AppLanguage language;
  final PermissionEngine permissions;

  @override
  Widget build(BuildContext context) {
    final text = AppStrings(language);
    final preset = roleAlertPresets.where(
      (item) => item.roleId == permissions.role.id,
    );
    final alerts = preset.isEmpty
        ? const ['Shift handover pending', 'Offline sync status normal']
        : preset.first.alerts;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SuperappSectionTitle(
              title: text.name(en: 'Role Alerts', id: 'Alert Role'),
            ),
            const SizedBox(height: 10),
            for (final alert in alerts)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.notifications_active_outlined),
                title: Text(alert),
                subtitle: Text(
                  text.name(
                    en: permissions.role.nameEn,
                    id: permissions.role.nameId,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OperationalPanel extends StatelessWidget {
  const _OperationalPanel({required this.module, required this.language});

  final ModuleConfig module;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    final text = AppStrings(language);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text.name(
                en: 'Live Operational Snapshot',
                id: 'Snapshot Operasional',
              ),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            _InfoRow(
              label: 'Module',
              value: text.name(en: module.nameEn, id: module.nameId),
            ),
            _InfoRow(
              label: 'Department',
              value: _departmentLabel(text, module.departmentId),
            ),
            _InfoRow(label: 'Config Source', value: 'mock_database.dart'),
            _InfoRow(
              label: 'Sensitive',
              value: module.sensitive ? 'yes' : 'no',
            ),
            _InfoRow(label: 'Critical', value: module.critical ? 'yes' : 'no'),
          ],
        ),
      ),
    );
  }
}

class _ApprovalCard extends StatelessWidget {
  const _ApprovalCard({
    required this.rule,
    required this.language,
    required this.onApprove,
    required this.onReject,
  });

  final ApprovalMatrixEntry rule;
  final AppLanguage language;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final text = AppStrings(language);
    final module = modules.firstWhere((item) => item.id == rule.moduleId);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text.name(en: module.nameEn, id: module.nameId),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(text.name(en: rule.descriptionEn, id: rule.descriptionId)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(label: Text('Level >= ${rule.minPermissionLevel}')),
                if (rule.threshold != null)
                  Chip(
                    label: Text(
                      'Threshold ${rule.threshold!.toStringAsFixed(0)}',
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onReject,
                    icon: const Icon(Icons.close),
                    label: Text(text.name(en: 'Reject', id: 'Reject')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onApprove,
                    icon: const Icon(Icons.check),
                    label: Text(text.name(en: 'Approve', id: 'Approve')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AuditTimelineCard extends StatelessWidget {
  const _AuditTimelineCard({required this.log, required this.onTap});

  final AuditLogEntry log;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = _auditColor(log);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Container(
                    width: 2,
                    height: 54,
                    color: color.withValues(alpha: 0.45),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            log.actionType,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        if (log.isCritical)
                          const Icon(
                            Icons.priority_high,
                            color: Color(0xFFF87171),
                            size: 20,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(log.description),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Chip(label: Text(log.userName)),
                        Chip(label: Text(log.department)),
                        Chip(label: Text(log.module)),
                        Chip(label: Text(log.status)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModuleTile extends StatelessWidget {
  const _ModuleTile({
    required this.module,
    required this.language,
    required this.permissions,
    required this.onTap,
    this.trailing,
  });

  final ModuleConfig module;
  final AppLanguage language;
  final PermissionEngine permissions;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final text = AppStrings(language);
    final actions = permissions
        .actionsFor(module.id)
        .map((item) => item.key)
        .join(' / ');
    return Card(
      child: ListTile(
        leading: Icon(_moduleIcon(module.iconKey)),
        title: Text(text.name(en: module.nameEn, id: module.nameId)),
        subtitle: Text(
          '${text.name(en: module.summaryEn, id: module.summaryId)}\n$actions',
        ),
        isThreeLine: true,
        trailing:
            trailing ??
            Icon(
              module.critical
                  ? Icons.warning_amber_outlined
                  : Icons.chevron_right,
              color: module.critical ? const Color(0xFFF59E0B) : null,
            ),
        onTap: onTap,
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    if (danger) {
      return OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFFF87171),
        ),
      );
    }
    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
    );
  }
}

class _FilterDropDown extends StatelessWidget {
  const _FilterDropDown({
    required this.label,
    required this.value,
    required this.values,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> values;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 170,
      child: DropdownButtonFormField<String>(
        initialValue: value,
        decoration: InputDecoration(labelText: label),
        items: [
          for (final item in values)
            DropdownMenuItem(value: item, child: Text(item)),
        ],
        onChanged: (value) {
          if (value != null) {
            onChanged(value);
          }
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _ValueCompareCard extends StatelessWidget {
  const _ValueCompareCard({
    required this.title,
    required this.value,
    required this.color,
  });

  final String title;
  final Map<String, Object?> value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: color.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Text(value.isEmpty ? '-' : value.toString()),
        ],
      ),
    );
  }
}

class _ShellTab {
  const _ShellTab({
    required this.label,
    required this.icon,
    required this.builder,
  });

  final String label;
  final IconData icon;
  final WidgetBuilder builder;
}

class _HomeConfig {
  const _HomeConfig({
    required this.title,
    required this.focusTitle,
    required this.icon,
    required this.color,
    required this.metrics,
  });

  final String title;
  final String focusTitle;
  final IconData icon;
  final Color color;
  final List<_Metric> metrics;
}

class _Metric {
  const _Metric(this.label, this.value, this.caption);

  final String label;
  final String value;
  final String caption;
}

IconData _moduleIcon(String key) {
  switch (key) {
    case 'analytics':
      return Icons.analytics_outlined;
    case 'terrain':
      return Icons.terrain_outlined;
    case 'radio':
      return Icons.settings_input_antenna_outlined;
    case 'build':
      return Icons.precision_manufacturing_outlined;
    case 'assignment':
      return Icons.assignment_outlined;
    case 'truck':
    case 'local_shipping':
      return Icons.local_shipping_outlined;
    case 'route':
      return Icons.alt_route_outlined;
    case 'fuel':
      return Icons.local_gas_station_outlined;
    case 'timer':
      return Icons.timer_outlined;
    case 'inventory':
      return Icons.inventory_2_outlined;
    case 'anchor':
      return Icons.anchor_outlined;
    case 'sailing':
    case 'directions_boat':
      return Icons.directions_boat_outlined;
    case 'science':
      return Icons.science_outlined;
    case 'folder':
      return Icons.folder_outlined;
    case 'badge':
      return Icons.badge_outlined;
    case 'calendar':
      return Icons.calendar_month_outlined;
    case 'event_available':
      return Icons.event_available_outlined;
    case 'payments':
      return Icons.payments_outlined;
    case 'people':
      return Icons.people_outline;
    case 'school':
      return Icons.school_outlined;
    case 'qr':
      return Icons.qr_code_scanner_outlined;
    case 'person_search':
      return Icons.person_search_outlined;
    case 'pass':
      return Icons.credit_card_outlined;
    case 'shield':
      return Icons.shield_outlined;
    case 'lock':
      return Icons.lock_outline;
    case 'report':
    case 'warning':
      return Icons.warning_amber_outlined;
    case 'visibility':
      return Icons.visibility_outlined;
    case 'fact_check':
      return Icons.fact_check_outlined;
    case 'assignment_turned_in':
      return Icons.assignment_turned_in_outlined;
    case 'rule':
      return Icons.rule_outlined;
    case 'emergency':
      return Icons.emergency_outlined;
    case 'water':
      return Icons.water_drop_outlined;
    case 'air':
      return Icons.air_outlined;
    case 'recycling':
      return Icons.recycling_outlined;
    case 'forest':
      return Icons.forest_outlined;
    case 'rain':
      return Icons.water_outlined;
    case 'waves':
      return Icons.waves_outlined;
    case 'shopping':
      return Icons.shopping_cart_outlined;
    case 'account_balance':
      return Icons.account_balance_outlined;
    case 'store':
      return Icons.store_outlined;
    case 'receipt':
      return Icons.receipt_long_outlined;
    case 'approval':
      return Icons.approval_outlined;
    case 'assignment_ind':
      return Icons.assignment_ind_outlined;
    case 'task':
      return Icons.task_outlined;
    case 'upload':
      return Icons.upload_file_outlined;
    case 'history':
      return Icons.history_outlined;
    case 'settings':
      return Icons.settings_outlined;
    default:
      return Icons.apps_outlined;
  }
}

IconData _actionIcon(PermissionAction action) {
  switch (action) {
    case PermissionAction.view:
      return Icons.visibility_outlined;
    case PermissionAction.create:
      return Icons.add_circle_outline;
    case PermissionAction.edit:
      return Icons.edit_outlined;
    case PermissionAction.delete:
      return Icons.delete_outline;
    case PermissionAction.approve:
      return Icons.verified_outlined;
    case PermissionAction.export:
      return Icons.file_download_outlined;
    case PermissionAction.configure:
      return Icons.tune_outlined;
  }
}

Color _auditColor(AuditLogEntry log) {
  if (log.status == 'failed' || log.isCritical) {
    return const Color(0xFFF87171);
  }
  if (log.actionType.contains('sync')) {
    return const Color(0xFF22D3EE);
  }
  if (log.actionType.startsWith('view')) {
    return const Color(0xFF94A3B8);
  }
  if (log.actionType.contains('reject')) {
    return const Color(0xFFF59E0B);
  }
  return const Color(0xFF34D399);
}

String _departmentLabel(AppStrings text, String departmentId) {
  final department = departments.firstWhere((item) => item.id == departmentId);
  return text.name(en: department.nameEn, id: department.nameId);
}

void _snack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
