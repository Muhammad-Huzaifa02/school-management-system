import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../domain/book_model.dart';
import 'library_provider.dart';

class IssueBookDialog extends ConsumerStatefulWidget {
  final BookModel? preSelectedBook;

  const IssueBookDialog({super.key, this.preSelectedBook});

  static void show(BuildContext context, {BookModel? book}) {
    showDialog(
      context: context,
      builder: (ctx) => IssueBookDialog(preSelectedBook: book),
    );
  }

  @override
  ConsumerState<IssueBookDialog> createState() => _IssueBookDialogState();
}

class _IssueBookDialogState extends ConsumerState<IssueBookDialog> {
  final _formKey = GlobalKey<FormState>();
  final _accessionController = TextEditingController();
  final _studentNameController = TextEditingController(text: 'Muhammad Ali Khan');
  final _rollNumberController = TextEditingController(text: '10A-01');
  final _dueDateController = TextEditingController(text: '2026-12-07');
  String _selectedBookTitle = 'Concepts of Physics (Vol I & II)';

  @override
  void initState() {
    super.initState();
    if (widget.preSelectedBook != null) {
      _accessionController.text = widget.preSelectedBook!.accessionNumber;
      _selectedBookTitle = widget.preSelectedBook!.title;
    } else {
      _accessionController.text = 'BK-10491';
    }
  }

  @override
  void dispose() {
    _accessionController.dispose();
    _studentNameController.dispose();
    _rollNumberController.dispose();
    _dueDateController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final rec = BookCirculationRecord(
        id: 'circ-${DateTime.now().millisecondsSinceEpoch}',
        accessionNumber: _accessionController.text.trim(),
        bookTitle: _selectedBookTitle,
        studentId: 'std-custom',
        studentName: _studentNameController.text.trim(),
        rollNumber: _rollNumberController.text.trim(),
        issueDate: DateTime.now().toIso8601String().split('T').first,
        dueDate: _dueDateController.text.trim(),
      );

      ref.read(libraryProvider.notifier).issueBook(rec);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Book "$_selectedBookTitle" issued to ${_studentNameController.text}.'),
          backgroundColor: AppColors.librarianBadge,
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
                        color: AppColors.librarianBadge.withAlpha(25),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.qr_code_scanner_rounded, color: AppColors.librarianBadge, size: 24),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Issue Library Volume (QR / Barcode)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                          Text('Central Library Circulation Desk', style: TextStyle(fontSize: 11, color: Colors.grey)),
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
                  controller: _accessionController,
                  decoration: const InputDecoration(
                    labelText: 'Accession / Barcode # *',
                    hintText: 'e.g. BK-10491',
                    prefixIcon: Icon(Icons.qr_code_rounded, size: 20),
                  ),
                  validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                ),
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

                TextFormField(
                  controller: _dueDateController,
                  decoration: const InputDecoration(
                    labelText: 'Return Due Date (14 Days Standard)',
                    prefixIcon: Icon(Icons.event_available_rounded, size: 20),
                  ),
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
                      icon: const Icon(Icons.check_rounded, size: 16),
                      label: const Text('Confirm Issue & Print Slip'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.librarianBadge,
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
