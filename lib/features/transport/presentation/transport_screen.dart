import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import 'transport_provider.dart';
import 'allocate_seat_dialog.dart';

class TransportScreen extends ConsumerStatefulWidget {
  const TransportScreen({super.key});

  @override
  ConsumerState<TransportScreen> createState() => _TransportScreenState();
}

class _TransportScreenState extends ConsumerState<TransportScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transState = ref.watch(transportProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final isMobile = ResponsiveLayout.isMobile(context);
    final isTablet = ResponsiveLayout.isTablet(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 12.0 : (isTablet ? 18.0 : 24.0),
          vertical: isMobile ? 12.0 : 20.0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Fleet & Transport Management',
                      style: TextStyle(
                        fontSize: isMobile ? 18 : 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Bus routes, vehicle compliance, driver tracking & seat allocation',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () => AllocateSeatDialog.show(context),
                  icon: const Icon(Icons.airline_seat_recline_normal_rounded, size: 16),
                  label: const Text('Allocate Student Seat'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.transportBadge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Metrics Bar
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  SizedBox(
                    width: 195,
                    child: _buildMetricTile(
                      'Fleet Capacity',
                      '${transState.totalFleetCapacity} Seats',
                      Icons.directions_bus_rounded,
                      AppColors.transportBadge,
                    ),
                  ),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 195,
                    child: _buildMetricTile(
                      'Active Commuters',
                      '${transState.totalOccupiedSeats} Students',
                      Icons.groups_rounded,
                      AppColors.primaryLight,
                    ),
                  ),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 195,
                    child: _buildMetricTile(
                      'Fleet Utilization',
                      '${transState.fleetUtilizationRate.toStringAsFixed(1)}%',
                      Icons.pie_chart_rounded,
                      AppColors.success,
                    ),
                  ),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 195,
                    child: _buildMetricTile(
                      'Available Seats',
                      '${transState.totalAvailableSeats} Vacant',
                      Icons.event_seat_rounded,
                      AppColors.secondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Tabs
            LiquidGlassContainer(
              borderRadius: 14,
              padding: const EdgeInsets.all(6),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: AppColors.primaryLight.withAlpha(isDark ? 60 : 35),
                  border: Border.all(
                    color: AppColors.primaryLight.withAlpha(100),
                  ),
                ),
                labelColor: isDark ? Colors.white : AppColors.primary,
                unselectedLabelColor: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
                labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                tabs: [
                  Tab(icon: const Icon(Icons.directions_bus_filled_rounded, size: 18), text: 'Fleet Vehicles (${transState.fleet.length})'),
                  Tab(icon: const Icon(Icons.alt_route_rounded, size: 18), text: 'Transit Routes (${transState.routes.length})'),
                  Tab(icon: const Icon(Icons.airline_seat_recline_normal_rounded, size: 18), text: 'Student Allocations (${transState.allocations.length})'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Tab Views
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildFleetTab(context, transState, isDark),
                  _buildRoutesTab(context, transState, isDark),
                  _buildAllocationsTab(context, transState, isDark),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricTile(String title, String val, IconData icon, Color color) {
    return LiquidGlassContainer(
      borderRadius: 16,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withAlpha(20),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(val, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                ),
                Text(
                  title,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFleetTab(
    BuildContext context,
    TransportState state,
    bool isDark,
  ) {
    final fleet = state.fleet;

    return ListView.separated(
      itemCount: fleet.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final bus = fleet[index];
        final seatPercent = bus.totalCapacity > 0
            ? bus.occupiedSeats / bus.totalCapacity
            : 0.0;

        return LiquidGlassContainer(
          borderRadius: 18,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.transportBadge.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      bus.busNumber,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.transportBadge,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Reg: ${bus.registrationNumber}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  const LiquidGlassBadge(label: 'Fitness Verified', color: AppColors.success, icon: Icons.verified_rounded),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Route: ${bus.assignedRoute}',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Text(
                'Driver: ${bus.driverName}  •  Contact: ${bus.driverPhone}  •  Fuel: ${bus.fuelStatus}',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 14),

              // Seat capacity progress
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Occupancy: ${bus.occupiedSeats} / ${bus.totalCapacity} Seats (${(seatPercent * 100).toInt()}%)',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Vacant: ${bus.availableSeats} Seats',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: bus.hasAvailableSeats ? AppColors.success : AppColors.error,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: seatPercent,
                backgroundColor: isDark ? Colors.black26 : Colors.black12,
                color: bus.hasAvailableSeats ? AppColors.transportBadge : AppColors.error,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRoutesTab(
    BuildContext context,
    TransportState state,
    bool isDark,
  ) {
    final routes = state.routes;

    return ListView.separated(
      itemCount: routes.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final rt = routes[index];
        return LiquidGlassContainer(
          borderRadius: 16,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.alt_route_rounded, color: AppColors.primaryLight, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      rt.routeName,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Text(
                    rt.busAssigned,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.transportBadge),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Morning Pickup: ${rt.morningTiming}  •  Afternoon Drop: ${rt.afternoonTiming}',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              const Text('Designated Corridor Stops:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: rt.stops.map((stop) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.lightGlassBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.pin_drop_rounded, size: 12, color: AppColors.primaryLight),
                        const SizedBox(width: 4),
                        Text(stop, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAllocationsTab(
    BuildContext context,
    TransportState state,
    bool isDark,
  ) {
    final allocs = state.allocations;

    return ListView.separated(
      itemCount: allocs.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final a = allocs[index];
        return LiquidGlassContainer(
          borderRadius: 14,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.transportBadge.withAlpha(25),
                child: Text(
                  a.studentName.substring(0, 1),
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.transportBadge),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a.studentName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    Text(
                      'Roll: ${a.rollNumber}  •  ${a.busNumber}  •  Stop: ${a.pickupStop}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('PKR ${a.monthlyFee.toInt()}/mo', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const Text('Challan Synced', style: TextStyle(fontSize: 10, color: AppColors.success)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
