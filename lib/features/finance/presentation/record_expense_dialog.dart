import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../domain/expense_model.dart';
import 'finance_provider.dart';

class RecordExpenseDialog extends ConsumerStatefulWidget {
  const RecordExpenseDialog({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => const RecordExpenseDialog(),
    );
  }

  @override
  ConsumerState<RecordExpenseDialog> createState() => _RecordExpenseDialogState();
}

class _RecordExpenseDialogState extends ConsumerState<RecordExpenseDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  String _category = 'Utilities';

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final amt = double.tryParse(_amountController.text.trim()) ?? 0.0;
      final exp = ExpenseRecord(
        id: 'exp-${DateTime.now().millisecondsSinceEpoch}',
        voucherNumber: 'EXP-2026-${(90 + ref.read(financeProvider).expenses.length + 1)}',
        title: _titleController.text.trim(),
        category: _category,
        amount: amt,
        date: DateTime.now().toIso8601String().split('T').first,
        recordedBy: 'Suleman Sheikh (Accountant)',
        isApprovedByPrincipal: true,
        isApprovedByOwner: amt < 50000.0, // If >= 50k, requires Owner sign-off
        notes: _notesController.text.trim(),
      );

      ref.read(financeProvider.notifier).recordExpense(exp);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(amt >= 50000.0
              ? 'High-value expenditure logged. Pending Owner approval.'
              : 'Expense recorded and ledger updated.'),
          backgroundColor: amt >= 50000.0 ? AppColors.warning : AppColors.success,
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
                        color: AppColors.error.withAlpha(25),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.request_quote_rounded,
                          color: AppColors.error, size: 24),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Record Institutional Expenditure',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Accounts & Expense Ledger',
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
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

                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Expense Description / Purpose *',
                    hintText: 'e.g. Science Lab Chemical Replenishment',
                    prefixIcon: Icon(Icons.description_outlined, size: 20),
                  ),
                  validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _category,
                        decoration: const InputDecoration(labelText: 'Category'),
                        items: [
                          'Utilities',
                          'Science Supplies',
                          'Printing & Stationary',
                          'Maintenance & Power',
                          'IT & Campus Hardware',
                          'Hospitality & Events',
                        ].map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 12)))).toList(),
                        onChanged: (v) => setState(() => _category = v!),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Amount (PKR) *',
                          prefixText: 'PKR ',
                          prefixIcon: Icon(Icons.money_rounded, size: 20),
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) return 'Required';
                          if (double.tryParse(val) == null) return 'Invalid amount';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'Vendor Name / Invoice Notes',
                    hintText: 'e.g. Paid to Al-Rehman Stationers via Cheque',
                    prefixIcon: Icon(Icons.store_outlined, size: 20),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Note: As per institutional policy, expenditures >= PKR 50,000 require Owner final authorization.',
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
                      icon: const Icon(Icons.save_rounded, size: 16),
                      label: const Text('Post Expense Voucher'),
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
