import 'user_role.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? avatarUrl;
  final String department;
  final String campus;
  final String? token;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.avatarUrl,
    required this.department,
    this.campus = 'Swiss Science School',
    this.token,
  });

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    UserRole? role,
    String? avatarUrl,
    String? department,
    String? campus,
    String? token,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      department: department ?? this.department,
      campus: campus ?? this.campus,
      token: token ?? this.token,
    );
  }

  // Pre-configured mock & seeded PostgreSQL accounts (default password: Admin@123)
  static List<UserModel> get demoAccounts => [
        const UserModel(
          id: 'usr-001',
          name: 'Mian Muhammad Nawaz',
          email: 'owner@swissscienceschool.edu.pk',
          role: UserRole.owner,
          department: 'Board of Governors',
        ),
        const UserModel(
          id: 'usr-002',
          name: 'Prof. Dr. Abdul Hameed',
          email: 'principal@swissscienceschool.edu.pk',
          role: UserRole.principal,
          department: 'Executive Administration',
        ),
        const UserModel(
          id: 'usr-003',
          name: 'Syed Munir Shah',
          email: 'vp@swissscienceschool.edu.pk',
          role: UserRole.vicePrincipal,
          department: 'Academic Supervision',
        ),
        const UserModel(
          id: 'usr-004',
          name: 'Sir Kamran Rafiq',
          email: 'teacher@swissscienceschool.edu.pk',
          role: UserRole.teacher,
          department: 'Senior Science Faculty',
        ),
        const UserModel(
          id: 'usr-005',
          name: 'Sheikh Rizwan Ullah',
          email: 'accounts@swissscienceschool.edu.pk',
          role: UserRole.accountant,
          department: 'Finance & Accounts',
        ),
        const UserModel(
          id: 'usr-006',
          name: 'Ms. Sadia Farooq',
          email: 'admissions@swissscienceschool.edu.pk',
          role: UserRole.admissionsOfficer,
          department: 'Admissions & Registrar',
        ),
        const UserModel(
          id: 'usr-007',
          name: 'Chaudhry Tariq Mahmood',
          email: 'exams@swissscienceschool.edu.pk',
          role: UserRole.examinationController,
          department: 'Examinations Branch',
        ),
        const UserModel(
          id: 'usr-008',
          name: 'Hafiz Muhammad Bilal',
          email: 'library@swissscienceschool.edu.pk',
          role: UserRole.librarian,
          department: 'Central Library',
        ),
        const UserModel(
          id: 'usr-009',
          name: 'Malik Zafar Iqbal',
          email: 'transport@swissscienceschool.edu.pk',
          role: UserRole.transportManager,
          department: 'Fleet & Logistics',
        ),
      ];

  static UserRole parseBackendRole(String? rawRole) {
    switch (rawRole) {
      case 'OWNER':
        return UserRole.owner;
      case 'PRINCIPAL':
        return UserRole.principal;
      case 'VICE_PRINCIPAL':
        return UserRole.vicePrincipal;
      case 'EXAM_CONTROLLER':
      case 'EXAMINATION_CONTROLLER':
        return UserRole.examinationController;
      case 'ACCOUNTANT':
        return UserRole.accountant;
      case 'ADMISSIONS_OFFICER':
        return UserRole.admissionsOfficer;
      case 'LIBRARIAN':
        return UserRole.librarian;
      case 'TRANSPORT_MANAGER':
        return UserRole.transportManager;
      case 'TEACHER':
      default:
        return UserRole.teacher;
    }
  }
}
