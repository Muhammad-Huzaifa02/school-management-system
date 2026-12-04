import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../domain/transport_model.dart';
import 'transport_provider.dart';

class AllocateSeatDialog extends ConsumerStatefulWidget {
  const AllocateSeatDialog({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => const AllocateSeatDialog(),
    );
  }

  @override
  ConsumerState<AllocateSeatDialog> createState() => _AllocateSeatDialogState();
}

class _AllocateSeatDialogState extends ConsumerState<AllocateSeatDialog> {
  final _formKey = GlobalKey<FormState>();
  final _studentNameController = TextEditingController(text: 'Ahmed Raza');
  final _rollNumberController = TextEditingController(text: '10A-03');
  final _stopController = TextEditingController(text: 'Shadman Roundabout');
  String _selectedBus = 'Bus 01';
  String _selectedRoute = 'Route 1: Gulberg to Lower Mall';

  @override
  void dispose() {
    _studentNameController.dispose();
    _rollNumberController.dispose();
    _stopController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final alloc = StudentSeatAllocation(
        id: 'alloc-${DateTime.now().millisecondsSinceEpoch}',
        studentId: 'std-003',
        studentName: _studentNameController.text.trim(),
        rollNumber: _rollNumberController.text.trim(),
        busNumber: _selectedBus,
        routeName: _selectedRoute,
        pickupStop: _stopController.text.trim(),
        monthlyFee: 3500,
      );

      ref.read(transportProvider.notifier).allocateSeat(alloc);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Seat allocated for ${_studentNameController.text} on $_selectedBus.'),
          backgroundColor: AppColors.transportBadge,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: LiquidGlassContainer(
          borderRadius: 24,
          padding: const EdgeInsets.all(28),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.transportBadge.withAlpha(25),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.directions_bus_rounded, color: AppColors.transportBadge, size: 24),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Allocate Student Bus Seat', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                          Text('Fleet & Student Commute Logistics', style: TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _studentNameController,
                        decoration: const InputDecoration(
                          labelText: 'Student Name *',
                          prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
                        ),
                        validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _rollNumberController,
                        decoration: const InputDecoration(
                          labelText: 'Roll # *',
                          prefixIcon: Icon(Icons.tag_rounded, size: 20),
                        ),
                        validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedBus,
                        decoration: const InputDecoration(labelText: 'Bus Vehicle'),
                        items: ['Bus 01', 'Bus 02', 'Bus 03', 'Bus 04']
                            .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                            .toList(),
                        onChanged: (v) => setState(() => _selectedBus = v!),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedRoute,
                        decoration: const InputDecoration(labelText: 'Assigned Route'),
                        items: [
                          'Route 1: Gulberg to Lower Mall',
                          'Route 2: Model Town to Campus',
                          'Route 3: Johar Town to Campus',
                        ].map((r) => DropdownMenuItem(value: r, child: Text(r, style: const TextStyle(fontSize: 12)))).toList(),
                        onChanged: (v) => setState(() => _selectedRoute = v!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _stopController,
                  decoration: const InputDecoration(
                    labelText: 'Designated Pickup / Drop-off Stop *',
                    hintText: 'e.g. Shadman Roundabout',
                    prefixIcon: Icon(Icons.pin_drop_outlined, size: 20),
                  ),
                  validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Monthly Transport Fee: PKR 3,500 will be added to the student\'s monthly fee challan automatically.',
                  style: TextStyle(fontSize: 11, color: Colors.grey, fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _submit,
                      icon: const Icon(Icons.airline_seat_recline_normal_rounded, size: 16),
                      label: const Text('Confirm Seat Allocation'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.transportBadge,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
