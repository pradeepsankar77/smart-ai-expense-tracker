import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:frontend/models/expense_model.dart';
import 'package:frontend/providers/expense_provider.dart';
import 'package:frontend/providers/auth_provider.dart';
import 'package:frontend/services/backend_api_service.dart';

class AddExpenseDialog extends StatefulWidget {
  const AddExpenseDialog({super.key});

  @override
  State<AddExpenseDialog> createState() => _AddExpenseDialogState();
}

class _AddExpenseDialogState extends State<AddExpenseDialog> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  String _selectedCategory = 'Food & Dining';
  String _selectedPaymentMethod = 'Card';
  bool _isScanningReceipt = false;

  final List<String> _categories = [
    'Food & Dining',
    'Shopping',
    'Transportation',
    'Bills & Utilities',
    'Entertainment',
    'Health & Fitness',
    'Subscriptions',
    'Uncategorized',
  ];

  final List<String> _paymentMethods = ['Card', 'Cash', 'UPI', 'Bank Transfer'];

  Future<void> _scanReceipt() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (image == null) return;

    setState(() {
      _isScanningReceipt = true;
    });

    final bytes = await image.readAsBytes();
    final authProv = Provider.of<AuthProvider>(context, listen: false);

    final result = await BackendApiService.parseReceipt(
      bytes: bytes,
      filename: image.name,
      userId: authProv.user?.id,
    );

    if (!mounted) return;

    setState(() {
      _isScanningReceipt = false;
    });

    if (result['extracted_data'] != null) {
      final data = result['extracted_data'];
      _titleController.text = data['title'] ?? 'Scanned Receipt';
      _amountController.text = (data['amount'] ?? 0.0).toString();
      if (_categories.contains(data['category_name'])) {
        _selectedCategory = data['category_name'];
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✨ AI Receipt scanned & fields auto-filled!'), backgroundColor: Color(0xFF6366F1)),
      );
    }
  }

  void _saveExpense() async {
    final title = _titleController.text.trim();
    final amountText = _amountController.text.trim();
    final amount = double.tryParse(amountText);

    if (title.isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid title and amount.')),
      );
      return;
    }

    final authProv = Provider.of<AuthProvider>(context, listen: false);
    final expenseProv = Provider.of<ExpenseProvider>(context, listen: false);

    final exp = ExpenseModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: authProv.user?.id ?? 'demo_user',
      title: title,
      amount: amount,
      categoryName: _selectedCategory,
      paymentMethod: _selectedPaymentMethod,
      date: DateTime.now(),
      notes: _notesController.text.trim(),
    );

    await expenseProv.addExpense(exp);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF1E293B),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Add Expense', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                OutlinedButton.icon(
                  onPressed: _isScanningReceipt ? null : _scanReceipt,
                  icon: _isScanningReceipt
                      ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF818CF8)))
                      : const Icon(Icons.qr_code_scanner, size: 18, color: Color(0xFF818CF8)),
                  label: Text('AI Scan Receipt', style: GoogleFonts.inter(color: const Color(0xFF818CF8), fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF6366F1)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _titleController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Title / Store Name',
                labelStyle: const TextStyle(color: Colors.white70),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.06),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Amount (\$)',
                labelStyle: const TextStyle(color: Colors.white70),
                prefixText: '\$ ',
                prefixStyle: const TextStyle(color: Colors.white),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.06),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    dropdownColor: const Color(0xFF0F172A),
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Category',
                      labelStyle: const TextStyle(color: Colors.white70),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.06),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                    items: _categories
                        .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedCategory = val);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedPaymentMethod,
                    dropdownColor: const Color(0xFF0F172A),
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Payment Method',
                      labelStyle: const TextStyle(color: Colors.white70),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.06),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                    items: _paymentMethods
                        .map((pm) => DropdownMenuItem(value: pm, child: Text(pm)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedPaymentMethod = val);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _saveExpense,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text('Save Expense', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
