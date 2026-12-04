import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/fee_challan_model.dart';
import '../domain/expense_model.dart';
import '../data/finance_mock_repository.dart';

class FinanceState {
  final List<FeeChallanModel> challans;
  final List<ExpenseRecord> expenses;
  final String searchQuery;
  final ChallanStatus? statusFilter;
  final bool isLoading;

  const FinanceState({
    required this.challans,
    required this.expenses,
    this.searchQuery = '',
    this.statusFilter,
    this.isLoading = false,
  });

  List<FeeChallanModel> get filteredChallans {
    return challans.where((ch) {
      final matchesSearch = searchQuery.isEmpty ||
          ch.studentName.toLowerCase().contains(searchQuery.toLowerCase()) ||
          ch.challanNumber.toLowerCase().contains(searchQuery.toLowerCase()) ||
          ch.rollNumber.toLowerCase().contains(searchQuery.toLowerCase());

      final matchesStatus = statusFilter == null || ch.status == statusFilter;

      return matchesSearch && matchesStatus;
    }).toList();
  }

  double get totalCollected => challans
      .where((c) => c.status == ChallanStatus.paid)
      .fold(0.0, (acc, c) => acc + c.totalPayable);

  double get totalOutstanding => challans
      .where((c) =>
          c.status == ChallanStatus.unpaid || c.status == ChallanStatus.overdue)
      .fold(0.0, (acc, c) => acc + c.totalPayable);

  double get totalExpenses =>
      expenses.fold(0.0, (acc, e) => acc + e.amount);

  double get netCashFlow => totalCollected - totalExpenses;

  FinanceState copyWith({
    List<FeeChallanModel>? challans,
    List<ExpenseRecord>? expenses,
    String? searchQuery,
    ChallanStatus? statusFilter,
    bool clearStatusFilter = false,
    bool? isLoading,
  }) {
    return FinanceState(
      challans: challans ?? this.challans,
      expenses: expenses ?? this.expenses,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter:
          clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class FinanceNotifier extends StateNotifier<FinanceState> {
  FinanceNotifier()
      : super(FinanceState(
          challans: FinanceMockRepository.getInitialChallans(),
          expenses: FinanceMockRepository.getInitialExpenses(),
        ));

  void setSearchQuery(String q) {
    state = state.copyWith(searchQuery: q);
  }

  void setStatusFilter(ChallanStatus? status) {
    state = state.copyWith(
      statusFilter: status,
      clearStatusFilter: status == null,
    );
  }

  void recordPayment(String challanId, String method) {
    final updatedChallans = state.challans.map((c) {
      if (c.id == challanId) {
        return c.copyWith(
          status: ChallanStatus.paid,
          paymentDate: DateTime.now().toIso8601String().split('T').first,
          receiptNumber: 'RCP-${(8800 + state.challans.length + 1)}',
          paymentMethod: method,
        );
      }
      return c;
    }).toList();

    state = state.copyWith(challans: updatedChallans);
  }

  void recordExpense(ExpenseRecord exp) {
    state = state.copyWith(expenses: [exp, ...state.expenses]);
  }

  void approveExpenseByOwner(String expenseId) {
    final updated = state.expenses.map((e) {
      if (e.id == expenseId) {
        return e.copyWith(isApprovedByOwner: true);
      }
      return e;
    }).toList();

    state = state.copyWith(expenses: updated);
  }
}

final financeProvider =
    StateNotifierProvider<FinanceNotifier, FinanceState>((ref) {
  return FinanceNotifier();
});
