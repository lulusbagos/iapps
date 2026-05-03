import 'package:flutter/material.dart';

import '../data/mock_database.dart';
import '../models/app_models.dart';

class UiDomainProfile {
  const UiDomainProfile({
    required this.brandLabel,
    required this.primary,
    required this.secondary,
    required this.surface,
    required this.panel,
    required this.roleAccent,
    required this.departmentAccent,
  });

  final String brandLabel;
  final Color primary;
  final Color secondary;
  final Color surface;
  final Color panel;
  final Color roleAccent;
  final Color departmentAccent;

  Color get shellStart =>
      Color.alphaBlend(primary.withValues(alpha: 0.11), surface);

  Color get shellEnd =>
      Color.alphaBlend(departmentAccent.withValues(alpha: 0.08), surface);

  Color get cardBorder =>
      Color.alphaBlend(primary.withValues(alpha: 0.22), panel);

  Color get chipBackground =>
      Color.alphaBlend(secondary.withValues(alpha: 0.20), panel);
}

UiDomainProfile resolveUiDomainProfile(UserProfile user) {
  final company = companies.firstWhere(
    (item) => item.id == user.companyId,
    orElse: () => companies.first,
  );
  final role = roles.firstWhere(
    (item) => item.id == user.roleId,
    orElse: () => roles.first,
  );

  final basePrimary = Color(company.primaryColor);
  final baseSecondary = Color(company.secondaryColor);
  final surface = Color(company.surfaceColor);
  final panel = Color(company.panelColor);

  final roleAccent = _roleTone(role.homeType);
  final departmentAccent = _departmentTone(user.departmentId);

  final blendedPrimary = Color.alphaBlend(
    roleAccent.withValues(alpha: 0.34),
    basePrimary,
  );
  final blendedSecondary = Color.alphaBlend(
    departmentAccent.withValues(alpha: 0.28),
    baseSecondary,
  );

  return UiDomainProfile(
    brandLabel: company.nameEn,
    primary: blendedPrimary,
    secondary: blendedSecondary,
    surface: surface,
    panel: panel,
    roleAccent: roleAccent,
    departmentAccent: departmentAccent,
  );
}

Color _departmentTone(String departmentId) {
  switch (departmentId) {
    case 'mine_ops':
      return const Color(0xFF34D399);
    case 'hauling':
      return const Color(0xFF60A5FA);
    case 'port_shipping':
      return const Color(0xFF2DD4BF);
    case 'hr':
      return const Color(0xFFA78BFA);
    case 'security':
      return const Color(0xFF38BDF8);
    case 'hse':
      return const Color(0xFFF87171);
    case 'environment':
      return const Color(0xFF86EFAC);
    case 'finance_procurement':
      return const Color(0xFFFB7185);
    case 'contractor':
      return const Color(0xFFEAB308);
    default:
      return const Color(0xFF94A3B8);
  }
}

Color _roleTone(String homeType) {
  switch (homeType) {
    case 'admin_command':
      return const Color(0xFF22D3EE);
    case 'executive_insight':
      return const Color(0xFFF59E0B);
    case 'mine_operation':
      return const Color(0xFF34D399);
    case 'hauling_command':
      return const Color(0xFF60A5FA);
    case 'port_command':
      return const Color(0xFF2DD4BF);
    case 'hr_people':
      return const Color(0xFFA78BFA);
    case 'gate_control':
      return const Color(0xFF38BDF8);
    case 'safety_command':
      return const Color(0xFFF87171);
    case 'environment_monitoring':
      return const Color(0xFF86EFAC);
    case 'finance_workflow':
      return const Color(0xFFFB7185);
    case 'contractor_task':
      return const Color(0xFFEAB308);
    default:
      return const Color(0xFF94A3B8);
  }
}
