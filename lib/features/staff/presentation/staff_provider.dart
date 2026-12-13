import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/staff_model.dart';
import '../domain/leave_application_model.dart';
import '../domain/payroll_model.dart';
import '../data/staff_mock_repository.dart';

class StaffState {
  final List<StaffModel> staffList;
  final List<LeaveApplicationModel> leaves;
  final List<PayrollRecord> payroll;
  final String searchQuery;
  final bool isLoading;

  const StaffState({
    required this.staffList,
    required this.leaves,
    required this.payroll,
    this.searchQuery = '',
    this.isLoading = false,
  });

  List<StaffModel> get filteredStaff => staffList.where((s) {
        return searchQuery.isEmpty ||
            s.fullName.toLowerCase().contains(searchQuery.toLowerCase()) ||
            s.staffId.toLowerCase().contains(searchQuery.toLowerCase()) ||
            s.department.toLowerCase().contains(searchQuery.toLowerCase()) ||
            s.designation.toLowerCase().contains(searchQuery.toLowerCase());
      }).toList();

  double get totalMonthlyPayroll =>
      payroll.fold(0.0, (acc, p) => acc + p.netDisbursed);

  int get facultyOnLeaveCount =>
      staffList.where((s) => s.status == StaffStatus.onLeave).length;

  StaffState copyWith({
    List<StaffModel>? staffList,
    List<LeaveApplicationModel>? leaves,
    List<PayrollRecord>? payroll,
    String? searchQuery,
    bool? isLoading,
  }) {
    return StaffState(
      staffList: staffList ?? this.staffList,
      leaves: leaves ?? this.leaves,
      payroll: payroll ?? this.payroll,
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class StaffNotifier extends StateNotifier<StaffState> {
  StaffNotifier()
      : super(StaffState(
          staffList: StaffMockRepository.getInitialStaff(),
          leaves: StaffMockRepository.getInitialLeaves(),
          payroll: StaffMockRepository.getInitialPayroll(),
        ));

  void setSearchQuery(String q) {
    state = state.copyWith(searchQuery: q);
  }

  void addStaff(StaffModel staff) {
    state = state.copyWith(staffList: [staff, ...state.staffList]);
  }

  void submitLeaveApplication(LeaveApplicationModel application) {
    state = state.copyWith(leaves: [application, ...state.leaves]);
  }

  void approveLeaveByVP(String leaveId) {
    final updated = state.leaves.map((l) {
      if (l.id == leaveId) {
        return l.copyWith(isApprovedByVP: true);
      }
      return l;
    }).toList();
    state = state.copyWith(leaves: updated);
  }

  void approveLeaveByPrincipal(String leaveId) {
    final updated = state.leaves.map((l) {
      if (l.id == leaveId) {
        return l.copyWith(
          isApprovedByPrincipal: true,
          status: LeaveStatus.approved,
        );
      }
      return l;
    }).toList();
    state = state.copyWith(leaves: updated);
  }

  void approvePayrollByOwner(String payrollId) {
    final updated = state.payroll.map((p) {
      if (p.id == payrollId) {
        return p.copyWith(
          isApprovedByOwner: true,
          paymentReference: 'PAY-HBL-NOV-${(10 + state.payroll.length + 1)}',
          disbursalDate: DateTime.now().toIso8601String().split('T').first,
        );
      }
      return p;
    }).toList();
    state = state.copyWith(payroll: updated);
  }
}

final staffProvider =
    StateNotifierProvider<StaffNotifier, StaffState>((ref) {
  return StaffNotifier();
});
