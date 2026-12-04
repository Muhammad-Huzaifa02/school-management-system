class BusVehicle {
  final String id;
  final String busNumber; // e.g. "Bus 01"
  final String registrationNumber; // e.g. "LEA-4891"
  final String driverName;
  final String driverPhone;
  final int totalCapacity;
  final int occupiedSeats;
  final String assignedRoute;
  final bool isFitnessCompliant;
  final String fuelStatus;

  const BusVehicle({
    required this.id,
    required this.busNumber,
    required this.registrationNumber,
    required this.driverName,
    required this.driverPhone,
    required this.totalCapacity,
    required this.occupiedSeats,
    required this.assignedRoute,
    this.isFitnessCompliant = true,
    this.fuelStatus = 'Full Tank (Diesel)',
  });

  bool get hasAvailableSeats => occupiedSeats < totalCapacity;
  int get availableSeats => totalCapacity - occupiedSeats;

  BusVehicle copyWith({
    String? id,
    String? busNumber,
    String? registrationNumber,
    String? driverName,
    String? driverPhone,
    int? totalCapacity,
    int? occupiedSeats,
    String? assignedRoute,
    bool? isFitnessCompliant,
    String? fuelStatus,
  }) {
    return BusVehicle(
      id: id ?? this.id,
      busNumber: busNumber ?? this.busNumber,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      driverName: driverName ?? this.driverName,
      driverPhone: driverPhone ?? this.driverPhone,
      totalCapacity: totalCapacity ?? this.totalCapacity,
      occupiedSeats: occupiedSeats ?? this.occupiedSeats,
      assignedRoute: assignedRoute ?? this.assignedRoute,
      isFitnessCompliant: isFitnessCompliant ?? this.isFitnessCompliant,
      fuelStatus: fuelStatus ?? this.fuelStatus,
    );
  }
}

class TransportRoute {
  final String id;
  final String routeName;
  final String morningTiming;
  final String afternoonTiming;
  final List<String> stops;
  final String busAssigned;

  const TransportRoute({
    required this.id,
    required this.routeName,
    required this.morningTiming,
    required this.afternoonTiming,
    required this.stops,
    required this.busAssigned,
  });
}

class StudentSeatAllocation {
  final String id;
  final String studentId;
  final String studentName;
  final String rollNumber;
  final String busNumber;
  final String routeName;
  final String pickupStop;
  final double monthlyFee;

  const StudentSeatAllocation({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.rollNumber,
    required this.busNumber,
    required this.routeName,
    required this.pickupStop,
    this.monthlyFee = 3500.0,
  });
}
