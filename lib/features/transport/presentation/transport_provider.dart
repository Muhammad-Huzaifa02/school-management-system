import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/transport_model.dart';
import '../data/transport_mock_repository.dart';

class TransportState {
  final List<BusVehicle> fleet;
  final List<TransportRoute> routes;
  final List<StudentSeatAllocation> allocations;
  final String searchQuery;
  final bool isLoading;

  const TransportState({
    required this.fleet,
    required this.routes,
    required this.allocations,
    this.searchQuery = '',
    this.isLoading = false,
  });

  int get totalFleetCapacity => fleet.fold(0, (acc, b) => acc + b.totalCapacity);
  int get totalOccupiedSeats => fleet.fold(0, (acc, b) => acc + b.occupiedSeats);
  int get totalAvailableSeats => totalFleetCapacity - totalOccupiedSeats;

  double get fleetUtilizationRate =>
      totalFleetCapacity > 0 ? (totalOccupiedSeats / totalFleetCapacity) * 100 : 0.0;

  TransportState copyWith({
    List<BusVehicle>? fleet,
    List<TransportRoute>? routes,
    List<StudentSeatAllocation>? allocations,
    String? searchQuery,
    bool? isLoading,
  }) {
    return TransportState(
      fleet: fleet ?? this.fleet,
      routes: routes ?? this.routes,
      allocations: allocations ?? this.allocations,
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class TransportNotifier extends StateNotifier<TransportState> {
  TransportNotifier()
      : super(TransportState(
          fleet: TransportMockRepository.getInitialFleet(),
          routes: TransportMockRepository.getInitialRoutes(),
          allocations: TransportMockRepository.getInitialAllocations(),
        ));

  void setSearchQuery(String q) {
    state = state.copyWith(searchQuery: q);
  }

  void allocateSeat(StudentSeatAllocation allocation) {
    final updatedFleet = state.fleet.map((bus) {
      if (bus.busNumber == allocation.busNumber && bus.hasAvailableSeats) {
        return bus.copyWith(occupiedSeats: bus.occupiedSeats + 1);
      }
      return bus;
    }).toList();

    state = state.copyWith(
      fleet: updatedFleet,
      allocations: [allocation, ...state.allocations],
    );
  }
}

final transportProvider =
    StateNotifierProvider<TransportNotifier, TransportState>((ref) {
  return TransportNotifier();
});
