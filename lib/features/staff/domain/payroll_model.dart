class PayrollRecord {
  final String id;
  final String staffId;
  final String staffName;
  final String designation;
  final String department;
  final String monthYear; // e.g. "November 2026"
  final double basicSalary;
  final double allowances;
  final double deductions;
  final bool isPreparedByAccountant;
  final bool isApprovedByPrincipal;
  final bool isApprovedByOwner;
  final String? paymentReference;
  final String? disbursalDate;

  const PayrollRecord({
    required this.id,
    required this.staffId,
    required this.staffName,
    required this.designation,
    required this.department,
    required this.monthYear,
    required this.basicSalary,
    required this.allowances,
    required this.deductions,
    this.isPreparedByAccountant = true,
    this.isApprovedByPrincipal = true,
    this.isApprovedByOwner = true,
    this.paymentReference,
    this.disbursalDate,
  });

  double get netDisbursed => basicSalary + allowances - deductions;

  PayrollRecord copyWith({
    String? id,
    String? staffId,
    String? staffName,
    String? designation,
    String? department,
    String? monthYear,
    double? basicSalary,
    double? allowances,
    double? deductions,
    bool? isPreparedByAccountant,
    bool? isApprovedByPrincipal,
    bool? isApprovedByOwner,
    String? paymentReference,
    String? disbursalDate,
  }) {
    return PayrollRecord(
      id: id ?? this.id,
      staffId: staffId ?? this.staffId,
      staffName: staffName ?? this.staffName,
      designation: designation ?? this.designation,
      department: department ?? this.department,
      monthYear: monthYear ?? this.monthYear,
      basicSalary: basicSalary ?? this.basicSalary,
      allowances: allowances ?? this.allowances,
      deductions: deductions ?? this.deductions,
      isPreparedByAccountant:
          isPreparedByAccountant ?? this.isPreparedByAccountant,
      isApprovedByPrincipal:
          isApprovedByPrincipal ?? this.isApprovedByPrincipal,
      isApprovedByOwner: isApprovedByOwner ?? this.isApprovedByOwner,
      paymentReference: paymentReference ?? this.paymentReference,
      disbursalDate: disbursalDate ?? this.disbursalDate,
    );
  }
}
