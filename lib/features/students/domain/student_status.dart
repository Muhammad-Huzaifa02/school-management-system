import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

enum StudentStatus {
  active,
  inactive,
  transferred,
  graduated,
}

extension StudentStatusExtension on StudentStatus {
  String get displayName {
    switch (this) {
      case StudentStatus.active:
        return 'Active';
      case StudentStatus.inactive:
        return 'Inactive';
      case StudentStatus.transferred:
        return 'Transferred';
      case StudentStatus.graduated:
        return 'Graduated';
    }
  }

  Color get color {
    switch (this) {
      case StudentStatus.active:
        return AppColors.success;
      case StudentStatus.inactive:
        return AppColors.warning;
      case StudentStatus.transferred:
        return AppColors.error;
      case StudentStatus.graduated:
        return AppColors.info;
    }
  }
}

enum AdmissionStage {
  inquiry,
  underReview,
  documentsVerified,
  principalApproved,
  enrolled,
  rejected,
}

extension AdmissionStageExtension on AdmissionStage {
  String get displayName {
    switch (this) {
      case AdmissionStage.inquiry:
        return 'Initial Inquiry';
      case AdmissionStage.underReview:
        return 'Under Review';
      case AdmissionStage.documentsVerified:
        return 'Documents Verified';
      case AdmissionStage.principalApproved:
        return 'Approved by Principal';
      case AdmissionStage.enrolled:
        return 'Enrolled';
      case AdmissionStage.rejected:
        return 'Rejected';
    }
  }

  Color get color {
    switch (this) {
      case AdmissionStage.inquiry:
        return const Color(0xFF94A3B8);
      case AdmissionStage.underReview:
        return AppColors.info;
      case AdmissionStage.documentsVerified:
        return AppColors.accent;
      case AdmissionStage.principalApproved:
        return AppColors.secondary;
      case AdmissionStage.enrolled:
        return AppColors.success;
      case AdmissionStage.rejected:
        return AppColors.error;
    }
  }
}
