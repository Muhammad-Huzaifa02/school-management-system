import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/audit_log_model.dart';
import '../data/audit_mock_repository.dart';

class AuditState {
  final List<AuditLogEntry> logs;
  final String searchQuery;
  final String selectedTypeFilter;

  const AuditState({
    required this.logs,
    this.searchQuery = '',
    this.selectedTypeFilter = 'All',
  });

  List<AuditLogEntry> get filteredLogs => logs.where((l) {
        final matchesSearch = searchQuery.isEmpty ||
            l.actionDetails.toLowerCase().contains(searchQuery.toLowerCase()) ||
            l.actorName.toLowerCase().contains(searchQuery.toLowerCase()) ||
            l.eventType.toLowerCase().contains(searchQuery.toLowerCase());

        final matchesType = selectedTypeFilter == 'All' ||
            l.eventType.toLowerCase() == selectedTypeFilter.toLowerCase();

        return matchesSearch && matchesType;
      }).toList();

  AuditState copyWith({
    List<AuditLogEntry>? logs,
    String? searchQuery,
    String? selectedTypeFilter,
  }) {
    return AuditState(
      logs: logs ?? this.logs,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedTypeFilter: selectedTypeFilter ?? this.selectedTypeFilter,
    );
  }
}

class AuditNotifier extends StateNotifier<AuditState> {
  AuditNotifier()
      : super(AuditState(logs: AuditMockRepository.getInitialLogs()));

  void setSearchQuery(String q) {
    state = state.copyWith(searchQuery: q);
  }

  void setTypeFilter(String type) {
    state = state.copyWith(selectedTypeFilter: type);
  }
}

final auditProvider = StateNotifierProvider<AuditNotifier, AuditState>((ref) {
  return AuditNotifier();
});
