import '../models/app_models.dart';

const approvalMatrix = <ApprovalMatrixEntry>[
  ApprovalMatrixEntry(
    id: 'ap_high_pr',
    moduleId: 'purchase_request',
    departmentId: 'finance_procurement',
    approverRoleIds: ['finance_user', 'executive'],
    minPermissionLevel: 60,
    threshold: 100000000,
    descriptionEn:
        'High value purchase requests require Finance and Executive approval.',
    descriptionId:
        'PR bernilai tinggi memerlukan approval Finance dan Executive.',
  ),
  ApprovalMatrixEntry(
    id: 'ap_incident',
    moduleId: 'incident_report',
    approverRoleIds: ['hse_user', 'executive'],
    minPermissionLevel: 60,
    descriptionEn:
        'Critical incident reports require HSE verification and executive acknowledgement.',
    descriptionId:
        'Insiden kritis memerlukan verifikasi HSE dan acknowledgement executive.',
  ),
  ApprovalMatrixEntry(
    id: 'ap_ptw',
    moduleId: 'permit_to_work',
    approverRoleIds: ['hse_user'],
    minPermissionLevel: 60,
    descriptionEn: 'Permit to Work requires authorized HSE approval.',
    descriptionId: 'Permit kerja memerlukan approval HSE berwenang.',
  ),
  ApprovalMatrixEntry(
    id: 'ap_leave',
    moduleId: 'leave',
    departmentId: 'hr',
    approverRoleIds: ['hr_user'],
    minPermissionLevel: 55,
    descriptionEn: 'Leave requests are approved by HR based on roster impact.',
    descriptionId: 'Permintaan cuti disetujui HR berdasarkan dampak roster.',
  ),
  ApprovalMatrixEntry(
    id: 'ap_budget',
    moduleId: 'budget',
    departmentId: 'finance_procurement',
    approverRoleIds: ['finance_user', 'executive'],
    minPermissionLevel: 60,
    threshold: 500000000,
    descriptionEn: 'Budget changes above threshold require executive approval.',
    descriptionId:
        'Perubahan budget di atas batas memerlukan approval executive.',
  ),
];
