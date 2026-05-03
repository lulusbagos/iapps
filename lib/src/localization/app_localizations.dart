import '../models/app_models.dart';

class AppStrings {
  const AppStrings(this.language);

  final AppLanguage language;

  bool get isId => language == AppLanguage.id;

  String get appTitle => 'IApps Command';
  String get home => isId ? 'Beranda' : 'Home';
  String get modules => isId ? 'Modul' : 'Modules';
  String get approvals => isId ? 'Approval' : 'Approvals';
  String get audit => isId ? 'Audit' : 'Audit';
  String get profile => isId ? 'Profil' : 'Profile';
  String get reports => isId ? 'Laporan' : 'Reports';
  String get search => isId ? 'Cari' : 'Search';
  String get department => isId ? 'Departemen' : 'Department';
  String get module => isId ? 'Modul' : 'Module';
  String get action => isId ? 'Aksi' : 'Action';
  String get status => isId ? 'Status' : 'Status';
  String get date => isId ? 'Tanggal' : 'Date';
  String get export => isId ? 'Export' : 'Export';
  String get online => isId ? 'Online' : 'Online';
  String get offline => isId ? 'Offline' : 'Offline';
  String get pendingSync => isId ? 'Menunggu sync' : 'Pending sync';
  String get dynamicAccess => 'Dynamic Role Command Access';
  String get immutableAudit => 'Immutable Audit Trail';
  String get noAccess => isId ? 'Akses tidak tersedia' : 'Access unavailable';
  String get hiddenSwitcherHint {
    return isId
        ? 'Tekan lama badge role untuk demo user switcher.'
        : 'Long press the role badge for the demo user switcher.';
  }

  String name({required String en, required String id}) {
    return isId ? id : en;
  }
}
