import 'student_status.dart';

class StudentModel {
  final String id;
  final String grNumber;
  final String rollNumber;
  final String fullName;
  final String gender;
  final String dateOfBirth;
  final String bloodGroup;
  final String grade;
  final String section;
  final String guardianName;
  final String guardianRelation;
  final String guardianCnic;
  final String guardianPhone;
  final String emergencyContact;
  final String residentialAddress;
  final String admissionDate;
  final String academicSession;
  final StudentStatus status;
  final String bFormNumber;
  final bool hasBFormSubmitted;
  final bool hasBirthCertificateSubmitted;
  final bool hasFatherCnicSubmitted;
  final bool hasLeavingCertificateSubmitted;
  final double attendanceRate;
  final String feeStatus;

  const StudentModel({
    required this.id,
    required this.grNumber,
    required this.rollNumber,
    required this.fullName,
    required this.gender,
    required this.dateOfBirth,
    required this.bloodGroup,
    required this.grade,
    required this.section,
    required this.guardianName,
    required this.guardianRelation,
    required this.guardianCnic,
    required this.guardianPhone,
    required this.emergencyContact,
    required this.residentialAddress,
    required this.admissionDate,
    this.academicSession = '2026-2027',
    this.status = StudentStatus.active,
    required this.bFormNumber,
    this.hasBFormSubmitted = true,
    this.hasBirthCertificateSubmitted = true,
    this.hasFatherCnicSubmitted = true,
    this.hasLeavingCertificateSubmitted = true,
    this.attendanceRate = 95.0,
    this.feeStatus = 'Paid',
  });

  StudentModel copyWith({
    String? id,
    String? grNumber,
    String? rollNumber,
    String? fullName,
    String? gender,
    String? dateOfBirth,
    String? bloodGroup,
    String? grade,
    String? section,
    String? guardianName,
    String? guardianRelation,
    String? guardianCnic,
    String? guardianPhone,
    String? emergencyContact,
    String? residentialAddress,
    String? admissionDate,
    String? academicSession,
    StudentStatus? status,
    String? bFormNumber,
    bool? hasBFormSubmitted,
    bool? hasBirthCertificateSubmitted,
    bool? hasFatherCnicSubmitted,
    bool? hasLeavingCertificateSubmitted,
    double? attendanceRate,
    String? feeStatus,
  }) {
    return StudentModel(
      id: id ?? this.id,
      grNumber: grNumber ?? this.grNumber,
      rollNumber: rollNumber ?? this.rollNumber,
      fullName: fullName ?? this.fullName,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      grade: grade ?? this.grade,
      section: section ?? this.section,
      guardianName: guardianName ?? this.guardianName,
      guardianRelation: guardianRelation ?? this.guardianRelation,
      guardianCnic: guardianCnic ?? this.guardianCnic,
      guardianPhone: guardianPhone ?? this.guardianPhone,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      residentialAddress: residentialAddress ?? this.residentialAddress,
      admissionDate: admissionDate ?? this.admissionDate,
      academicSession: academicSession ?? this.academicSession,
      status: status ?? this.status,
      bFormNumber: bFormNumber ?? this.bFormNumber,
      hasBFormSubmitted: hasBFormSubmitted ?? this.hasBFormSubmitted,
      hasBirthCertificateSubmitted:
          hasBirthCertificateSubmitted ?? this.hasBirthCertificateSubmitted,
      hasFatherCnicSubmitted:
          hasFatherCnicSubmitted ?? this.hasFatherCnicSubmitted,
      hasLeavingCertificateSubmitted:
          hasLeavingCertificateSubmitted ?? this.hasLeavingCertificateSubmitted,
      attendanceRate: attendanceRate ?? this.attendanceRate,
      feeStatus: feeStatus ?? this.feeStatus,
    );
  }
}

class AdmissionApplicationModel {
  final String id;
  final String applicationNumber;
  final String applicantName;
  final String gender;
  final String dateOfBirth;
  final String appliedGrade;
  final String guardianName;
  final String guardianPhone;
  final String guardianCnic;
  final String submissionDate;
  final AdmissionStage stage;
  final String? reviewerNotes;
  final bool documentsVerified;
  final bool principalApproved;

  const AdmissionApplicationModel({
    required this.id,
    required this.applicationNumber,
    required this.applicantName,
    required this.gender,
    required this.dateOfBirth,
    required this.appliedGrade,
    required this.guardianName,
    required this.guardianPhone,
    required this.guardianCnic,
    required this.submissionDate,
    required this.stage,
    this.reviewerNotes,
    this.documentsVerified = false,
    this.principalApproved = false,
  });

  AdmissionApplicationModel copyWith({
    String? id,
    String? applicationNumber,
    String? applicantName,
    String? gender,
    String? dateOfBirth,
    String? appliedGrade,
    String? guardianName,
    String? guardianPhone,
    String? guardianCnic,
    String? submissionDate,
    AdmissionStage? stage,
    String? reviewerNotes,
    bool? documentsVerified,
    bool? principalApproved,
  }) {
    return AdmissionApplicationModel(
      id: id ?? this.id,
      applicationNumber: applicationNumber ?? this.applicationNumber,
      applicantName: applicantName ?? this.applicantName,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      appliedGrade: appliedGrade ?? this.appliedGrade,
      guardianName: guardianName ?? this.guardianName,
      guardianPhone: guardianPhone ?? this.guardianPhone,
      guardianCnic: guardianCnic ?? this.guardianCnic,
      submissionDate: submissionDate ?? this.submissionDate,
      stage: stage ?? this.stage,
      reviewerNotes: reviewerNotes ?? this.reviewerNotes,
      documentsVerified: documentsVerified ?? this.documentsVerified,
      principalApproved: principalApproved ?? this.principalApproved,
    );
  }
}
