import '../models/app_models.dart';

const departments = <Department>[
  Department(
    id: 'all',
    nameEn: 'All Departments',
    nameId: 'Semua Departemen',
    siteScope: ['North Pit', 'Hauling Road', 'Port', 'Head Office'],
  ),
  Department(
    id: 'mine_ops',
    nameEn: 'Mine Operation',
    nameId: 'Operasi Tambang',
    siteScope: ['North Pit', 'South Pit'],
  ),
  Department(
    id: 'hauling',
    nameEn: 'Hauling',
    nameId: 'Pengangkutan',
    siteScope: ['Hauling Road', 'ROM Pad'],
  ),
  Department(
    id: 'port_shipping',
    nameEn: 'Port & Shipping',
    nameId: 'Pelabuhan & Pengapalan',
    siteScope: ['Port', 'Jetty 1', 'Jetty 2'],
  ),
  Department(
    id: 'hr',
    nameEn: 'Human Resources',
    nameId: 'Sumber Daya Manusia',
    siteScope: ['Head Office', 'Camp'],
  ),
  Department(
    id: 'security',
    nameEn: 'Security',
    nameId: 'Keamanan',
    siteScope: ['Main Gate', 'Port Gate', 'Camp Gate'],
  ),
  Department(
    id: 'hse',
    nameEn: 'Health, Safety & Environment',
    nameId: 'Kesehatan, Keselamatan & Lingkungan',
    siteScope: ['North Pit', 'Port', 'Camp'],
  ),
  Department(
    id: 'environment',
    nameEn: 'Environment',
    nameId: 'Lingkungan',
    siteScope: ['Sediment Pond', 'River Point', 'Reclamation Area'],
  ),
  Department(
    id: 'finance_procurement',
    nameEn: 'Finance & Procurement',
    nameId: 'Keuangan & Pengadaan',
    siteScope: ['Head Office'],
  ),
  Department(
    id: 'contractor',
    nameEn: 'Contractor',
    nameId: 'Kontraktor',
    siteScope: ['Assigned Work Area'],
  ),
];
