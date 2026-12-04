import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// The 9 approved role types defined in the SRS Specification for
/// Govt. Central Model School, Lahore.
enum UserRole {
  owner(
    displayName: 'Owner / Board',
    description: 'Institutional oversight, policy approvals, and global audit.',
    icon: Icons.verified_user_rounded,
    color: AppColors.ownerBadge,
    authorityLevel: 100,
  ),
  principal(
    displayName: 'Principal',
    description: 'Academic & staff leadership, admissions finalization, school administration.',
    icon: Icons.school_rounded,
    color: AppColors.principalBadge,
    authorityLevel: 90,
  ),
  vicePrincipal(
    displayName: 'Vice Principal',
    description: 'Daily operations, teacher coordination, discipline & student tracking.',
    icon: Icons.supervisor_account_rounded,
    color: AppColors.vicePrincipalBadge,
    authorityLevel: 80,
  ),
  examinationController(
    displayName: 'Examination Controller',
    description: 'Exam timetables, grade curves, marks approval & report card generation.',
    icon: Icons.assessment_rounded,
    color: AppColors.examControllerBadge,
    authorityLevel: 70,
  ),
  accountant(
    displayName: 'Accountant',
    description: 'Fee challan generation, collections, expense ledger & payroll.',
    icon: Icons.account_balance_wallet_rounded,
    color: AppColors.accountantBadge,
    authorityLevel: 60,
  ),
  admissionsOfficer(
    displayName: 'Admissions Officer',
    description: 'Inquiries, application verification, student onboarding & documentation.',
    icon: Icons.person_add_alt_1_rounded,
    color: AppColors.admissionsBadge,
    authorityLevel: 50,
  ),
  teacher(
    displayName: 'Teacher',
    description: 'Class management, attendance, homework & gradebook assessments.',
    icon: Icons.menu_book_rounded,
    color: AppColors.teacherBadge,
    authorityLevel: 40,
  ),
  librarian(
    displayName: 'Librarian',
    description: 'Cataloging, QR/barcode scanning, book circulation & overdue fines.',
    icon: Icons.local_library_rounded,
    color: AppColors.librarianBadge,
    authorityLevel: 30,
  ),
  transportManager(
    displayName: 'Transport Manager',
    description: 'Fleet operations, bus routes, driver assignments & student pickups.',
    icon: Icons.directions_bus_rounded,
    color: AppColors.transportBadge,
    authorityLevel: 30,
  );

  const UserRole({
    required this.displayName,
    required this.description,
    required this.icon,
    required this.color,
    required this.authorityLevel,
  });

  final String displayName;
  final String description;
  final IconData icon;
  final Color color;
  final int authorityLevel;
}

