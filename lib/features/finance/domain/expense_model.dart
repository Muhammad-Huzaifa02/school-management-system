class ExpenseRecord {
  final String id;
  final String voucherNumber;
  final String title;
  final String category;
  final double amount;
  final String date;
  final String recordedBy;
  final bool isApprovedByPrincipal;
  final bool isApprovedByOwner;
  final String? notes;

  const ExpenseRecord({
    required this.id,
    required this.voucherNumber,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    required this.recordedBy,
    this.isApprovedByPrincipal = true,
    this.isApprovedByOwner = true,
    this.notes,
  });

  bool get requiresOwnerApproval => amount >= 50000.0;
  bool get isFullyApproved =>
      isApprovedByPrincipal && (!requiresOwnerApproval || isApprovedByOwner);

  ExpenseRecord copyWith({
    String? id,
    String? voucherNumber,
    String? title,
    String? category,
    double? amount,
    String? date,
    String? recordedBy,
    bool? isApprovedByPrincipal,
    bool? isApprovedByOwner,
    String? notes,
  }) {
    return ExpenseRecord(
      id: id ?? this.id,
      voucherNumber: voucherNumber ?? this.voucherNumber,
      title: title ?? this.title,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      recordedBy: recordedBy ?? this.recordedBy,
      isApprovedByPrincipal:
          isApprovedByPrincipal ?? this.isApprovedByPrincipal,
      isApprovedByOwner: isApprovedByOwner ?? this.isApprovedByOwner,
      notes: notes ?? this.notes,
    );
  }
}
