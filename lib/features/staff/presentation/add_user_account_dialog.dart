import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../../auth/domain/user_role.dart';
import '../domain/staff_model.dart';
import 'staff_provider.dart';

/// App-Based User & Account Creation Dialog.
/// Allows privileged users (Owner, Principal, Vice Principal) to create real accounts directly from the app UI.
class AddUserAccountDialog extends ConsumerStatefulWidget {
  const AddUserAccountDialog({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const AddUserAccountDialog(),
    );
  }

  @override
  ConsumerState<AddUserAccountDialog> createState() =>
      _AddUserAccountDialogState();
}

class _AddUserAccountDialogState
    extends ConsumerState<AddUserAccountDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController(text: r'Admin@123');
  final _departmentController = TextEditingController();

  UserRole _selectedRole = UserRole.teacher;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _departmentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);

      final api = ref.read(apiClientProvider);

      final email = _emailController.text.trim();
      final fullName = _nameController.text.trim();
      final password = _passwordController.text;
      final department = _departmentController.text.trim().isEmpty
          ? _selectedRole.displayName
          : _departmentController.text.trim();

      // 1. Send API creation request to backend
      await api.post('/staff', {
        'employeeCode': 'EMP-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
        'fullName': fullName,
        'email': email,
        'password': password,
        'role': _selectedRole.name.toUpperCase(),
        'department': department,
        'cnic': '35202-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}-1',
        'phone': '+92 300 0000000',
      });

      // 2. Add new staff account to Riverpod state
      final newStaff = StaffModel(
        id: 'fac-${DateTime.now().millisecondsSinceEpoch}',
        staffId: 'EMP-${(100 + ref.read(staffProvider).staffList.length + 1)}',
        fullName: fullName,
        email: email,
        designation: _selectedRole.displayName,
        department: department,
        phone: '+92 300 1234567',
        cnic: '35202-1234567-1',
        basicSalary: 85000.0,
        qualification: 'M.Sc / M.A University Degree',
        joiningDate: DateTime.now().toIso8601String().split('T').first,
        status: StaffStatus.active,
        assignedSubjects: ['General Science', _selectedRole.displayName],
      );

      ref.read(staffProvider.notifier).addStaff(newStaff);

      if (mounted) {
        setState(() => _isLoading = false);
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Account for "$fullName" (${_selectedRole.displayName}) created successfully! Login with $email / $password'),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: LiquidGlassContainer(
          borderRadius: 24,
          padding: const EdgeInsets.all(24),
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
                        color: AppColors.primaryLight.withAlpha(25),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.person_add_alt_1_rounded,
                          color: AppColors.primaryLight, size: 24),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Text(
                        'Create New User Account',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full Name *',
                    hintText: 'e.g. Sir Kamran Rafiq',
                    prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
                  ),
                  validator: (val) =>
                      val == null || val.trim().isEmpty ? 'Please enter full name' : null,
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Login Email / Identifier *',
                    hintText: 'e.g. kamran.teacher@sss.edu.pk',
                    prefixIcon: Icon(Icons.email_outlined, size: 20),
                  ),
                  validator: (val) =>
                      val == null || val.trim().isEmpty ? 'Please enter email' : null,
                ),
                const SizedBox(height: 12),

                DropdownButtonFormField<UserRole>(
                  initialValue: _selectedRole,
                  decoration: const InputDecoration(
                    labelText: 'Account Role *',
                    prefixIcon: Icon(Icons.badge_outlined, size: 20),
                  ),
                  items: UserRole.values.map((role) {
                    return DropdownMenuItem<UserRole>(
                      value: role,
                      child: Row(
                        children: [
                          Icon(role.icon, size: 16, color: role.color),
                          const SizedBox(width: 8),
                          Text(role.displayName),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedRole = val);
                  },
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _departmentController,
                  decoration: const InputDecoration(
                    labelText: 'Department / Specialization',
                    hintText: 'e.g. Senior Science Faculty',
                    prefixIcon: Icon(Icons.apartment_rounded, size: 20),
                  ),
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _passwordController,
                  decoration: const InputDecoration(
                    labelText: 'Password *',
                    prefixIcon: Icon(Icons.lock_outline_rounded, size: 20),
                  ),
                  validator: (val) =>
                      val == null || val.isEmpty ? 'Please enter password' : null,
                ),
                const SizedBox(height: 20),

                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _submit,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.check_circle_rounded, size: 18),
                  label: Text(_isLoading ? 'Creating Account...' : 'Create Account'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
