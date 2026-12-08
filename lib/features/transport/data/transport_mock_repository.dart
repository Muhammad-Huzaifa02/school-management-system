import '../domain/transport_model.dart';

class TransportMockRepository {
  static List<BusVehicle> getInitialFleet() {
    return const [
      BusVehicle(
        id: 'bus-001',
        busNumber: 'Bus 01',
        registrationNumber: 'LEA-4891',
        driverName: 'Muhammad Akram',
        driverPhone: '+92 300 9988771',
        totalCapacity: 45,
        occupiedSeats: 40,
        assignedRoute: 'Route 1: Gulberg III -> Lower Mall Campus',
        isFitnessCompliant: true,
      ),
      BusVehicle(
        id: 'bus-002',
        busNumber: 'Bus 02',
        registrationNumber: 'LEB-2014',
        driverName: 'Shaukat Hayat',
        driverPhone: '+92 321 4455662',
        totalCapacity: 45,
        occupiedSeats: 42,
        assignedRoute: 'Route 2: Model Town / Faisal Town -> Lower Mall',
        isFitnessCompliant: true,
      ),
      BusVehicle(
        id: 'bus-003',
        busNumber: 'Bus 03',
        registrationNumber: 'LEC-7712',
        driverName: 'Abdul Ghafoor',
        driverPhone: '+92 333 1122334',
        totalCapacity: 45,
        occupiedSeats: 36,
        assignedRoute: 'Route 3: Johar Town / Wapda Town -> Campus',
        isFitnessCompliant: true,
      ),
      BusVehicle(
        id: 'bus-004',
        busNumber: 'Bus 04',
        registrationNumber: 'LED-9981',
        driverName: 'Rashid Mehmood',
        driverPhone: '+92 345 7788991',
        totalCapacity: 35,
        occupiedSeats: 28,
        assignedRoute: 'Route 4: Shadman / Jail Road -> Campus',
        isFitnessCompliant: true,
      ),
    ];
  }

  static List<TransportRoute> getInitialRoutes() {
    return const [
      TransportRoute(
        id: 'rt-001',
        routeName: 'Route 1: Gulberg to Lower Mall',
        morningTiming: '06:45 AM - 07:35 AM',
        afternoonTiming: '01:45 PM - 02:35 PM',
        stops: ['Main Market Gulberg', 'Liberty Roundabout', 'Ghaus-ul-Azam Road', 'Mozang Chungi', 'Swiss Science School Main Campus'],
        busAssigned: 'Bus 01 (LEA-4891)',
      ),
      TransportRoute(
        id: 'rt-002',
        routeName: 'Route 2: Model Town to Campus',
        morningTiming: '06:40 AM - 07:40 AM',
        afternoonTiming: '01:45 PM - 02:45 PM',
        stops: ['Model Town C-Block', 'Peco Road', 'Faisal Town Roundabout', 'Canal Bank Road', 'Swiss Science School Main Campus'],
        busAssigned: 'Bus 02 (LEB-2014)',
      ),
      TransportRoute(
        id: 'rt-003',
        routeName: 'Route 3: Johar Town to Campus',
        morningTiming: '06:30 AM - 07:40 AM',
        afternoonTiming: '01:45 PM - 02:50 PM',
        stops: ['Shaukat Khanum Chowk', 'Allah Hoo Chowk', 'Doctors Hospital', 'Thokar Niaz Baig', 'Swiss Science School Main Campus'],
        busAssigned: 'Bus 03 (LEC-7712)',
      ),
    ];
  }

  static List<StudentSeatAllocation> getInitialAllocations() {
    return const [
      StudentSeatAllocation(
        id: 'alloc-001',
        studentId: 'std-001',
        studentName: 'Muhammad Ali Khan',
        rollNumber: '10A-01',
        busNumber: 'Bus 02',
        routeName: 'Route 2: Model Town to Campus',
        pickupStop: 'Model Town C-Block',
        monthlyFee: 3500,
      ),
      StudentSeatAllocation(
        id: 'alloc-002',
        studentId: 'std-002',
        studentName: 'Hamza Bilal',
        rollNumber: '10A-02',
        busNumber: 'Bus 01',
        routeName: 'Route 1: Gulberg to Lower Mall',
        pickupStop: 'Main Market Gulberg',
        monthlyFee: 3500,
      ),
    ];
  }
}
