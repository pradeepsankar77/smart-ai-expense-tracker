import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:frontend/providers/expense_provider.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  late double _tempBudget;

  @override
  void initState() {
    super.initState();
    _tempBudget = Provider.of<ExpenseProvider>(context, listen: false).monthlyBudget;
  }

  @override
  Widget build(BuildContext context) {
    final expenseProv = Provider.of<ExpenseProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        title: Text('Monthly Budget Goals', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white)),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Set Overall Monthly Budget', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 8),
                  Text('Adjust your target limit to get custom AI budget warnings.', style: GoogleFonts.inter(color: Colors.white54, fontSize: 13)),
                  const SizedBox(height: 20),
                  Text('\$${_tempBudget.toStringAsFixed(0)}', style: GoogleFonts.outfit(fontSize: 36, fontWeight: FontWeight.bold, color: const Color(0xFF818CF8))),
                  Slider(
                    value: _tempBudget,
                    min: 500,
                    max: 10000,
                    divisions: 19,
                    activeColor: const Color(0xFF6366F1),
                    inactiveColor: Colors.white12,
                    onChanged: (val) {
                      setState(() {
                        _tempBudget = val;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        expenseProv.updateMonthlyBudget(_tempBudget);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Monthly budget updated!'), backgroundColor: Color(0xFF6366F1)),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6366F1),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text('Update Target Budget', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('Category Spending vs Budget Target', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 12),
            for (final e in expenseProv.categoryTotals.entries) ...[
              Builder(
                builder: (context) {
                  final catSpent = e.value;
                  final catLimit = _tempBudget * 0.25; // estimated 25% allocation
                  final progress = (catSpent / catLimit).clamp(0.0, 1.0);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(e.key, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white)),
                            Text('\$${catSpent.toStringAsFixed(2)} / \$${catLimit.toStringAsFixed(0)}',
                                style: GoogleFonts.inter(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        LinearProgressIndicator(
                          value: progress,
                          backgroundColor: Colors.white10,
                          valueColor: AlwaysStoppedAnimation<Color>(progress > 0.9 ? Colors.redAccent : const Color(0xFF6366F1)),
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
