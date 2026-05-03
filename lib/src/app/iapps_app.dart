import 'package:flutter/material.dart';

import '../data/mock_database.dart';
import '../models/app_models.dart';
import '../screens/command_shell.dart';
import '../ui/superapp_ui_preset.dart';
import '../utils/audit_logger.dart';
import '../utils/permissions.dart';

class IAppsApp extends StatefulWidget {
  const IAppsApp({super.key});

  @override
  State<IAppsApp> createState() => _IAppsAppState();
}

class _IAppsAppState extends State<IAppsApp> {
  final AuditLogger _auditLogger = AuditLogger();
  AppLanguage _language = AppLanguage.id;
  UserProfile _currentUser = demoUsers.first;

  @override
  void initState() {
    super.initState();
    final permissions = PermissionEngine(_currentUser);
    _auditLogger.logAudit(
      user: _currentUser,
      permissions: permissions,
      actionType: 'login',
      module: 'auth',
      screenName: 'Login',
      entityType: 'session',
      entityId: _currentUser.sessionId,
      description: '${_currentUser.name} logged in to demo session.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = resolveUiDomainProfile(_currentUser);
    return MaterialApp(
      title: 'IApps Command',
      debugShowCheckedModeBanner: false,
      theme: _theme(profile),
      home: CommandShell(
        user: _currentUser,
        language: _language,
        auditLogger: _auditLogger,
        onLanguageChanged: (language) => setState(() => _language = language),
        onUserChanged: _switchUser,
      ),
    );
  }

  void _switchUser(UserProfile nextUser) {
    if (nextUser.id == _currentUser.id) {
      return;
    }
    final previousUser = _currentUser;
    _auditLogger.logAudit(
      user: previousUser,
      permissions: PermissionEngine(previousUser),
      actionType: 'logout',
      module: 'auth',
      screenName: 'Profile',
      entityType: 'session',
      entityId: previousUser.sessionId,
      description: '${previousUser.name} ended the demo session.',
    );
    setState(() {
      _currentUser = nextUser;
    });
    _auditLogger.logAudit(
      user: nextUser,
      permissions: PermissionEngine(nextUser),
      actionType: 'login',
      module: 'auth',
      screenName: 'Login',
      entityType: 'session',
      entityId: nextUser.sessionId,
      description: '${nextUser.name} switched into the demo session.',
    );
  }

  ThemeData _theme(UiDomainProfile profile) {
    final surface = profile.surface;
    final panel = profile.panel;
    final primary = profile.primary;
    final secondary = profile.secondary;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: surface,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        brightness: Brightness.dark,
        surface: surface,
        primary: primary,
        secondary: secondary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: panel,
        indicatorColor: primary.withValues(alpha: 0.2),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(color: Colors.white.withValues(alpha: 0.9)),
        ),
      ),
      cardTheme: CardThemeData(
        color: panel,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF0F172A),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF334155)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF334155)),
        ),
      ),
    );
  }
}
