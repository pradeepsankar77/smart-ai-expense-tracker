import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:frontend/providers/expense_provider.dart';
import 'package:frontend/providers/auth_provider.dart';
import 'package:frontend/screens/ai_chatbox_screen.dart';
import 'package:frontend/screens/add_expense_dialog.dart';
import 'package:frontend/screens/budget_screen.dart';

class SuperDashboardScreen extends StatefulWidget {
  const SuperDashboardScreen({super.key});

  @override
  State<SuperDashboardScreen> createState() => _SuperDashboardScreenState();
}

class _SuperDashboardScreenState extends State<SuperDashboardScreen> {
  int _touchedPieIndex = -1;
  int _selectedTab = 0;

  final Map<String, Color> _categoryColors = {
    'Food & Dining': const Color(0xFFEC4899),
    'Shopping': const Color(0xFF8B5CF6),
    'Transportation': const Color(0xFF3B82F6),
    'Bills & Utilities': const Color(0xFFEF4444),
    'Entertainment': const Color(0xFF10B981),
    'Health & Fitness': const Color(0xFFF59E0B),
    'Subscriptions': const Color(0xFF6366F1),
    'Uncategorized': const Color(0xFF94A3B8),
  };

  Color _getCategoryColor(String name) {
    return _categoryColors[name] ?? const Color(0xFF64748B);
  }

  @override
  Widget build(BuildContext context) {
    final expenseProv = Provider.of<ExpenseProvider>(context);
    final authProv = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.bolt_rounded, color: Color(0xFF818CF8), size: 24),
            ),
            const SizedBox(width: 12),
            Text(
              'Super Dashboard',
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_balance_wallet_outlined, color: Colors.white70),
            tooltip: 'Budget Goals',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BudgetScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.smart_toy_outlined, color: Color(0xFF818CF8)),
            tooltip: '24/7 AI Chatbot',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AiChatboxScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            tooltip: 'Sign Out',
            onPressed: () => authProv.signOut(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => expenseProv.loadExpenses(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Banner & Financial Health Score
              _buildTopSummaryCards(expenseProv),
              const SizedBox(height: 20),

              // AI Insights Banner
              _buildAiInsightsBanner(expenseProv),
              const SizedBox(height: 20),

              // Spending Visualizations (fl_chart Donut Pie & Bar Chart)
              _buildChartVisualizations(expenseProv),
              const SizedBox(height: 24),

              // Recent Transactions Header & List
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Transactions',
                    style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  TextButton.icon(
                    onPressed: () => _openAddExpenseModal(context),
                    icon: const Icon(Icons.add_circle_outline, size: 18, color: Color(0xFF818CF8)),
                    label: Text('Add Expense', style: GoogleFonts.inter(color: const Color(0xFF818CF8))),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildRecentTransactionsList(expenseProv),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddExpenseModal(context),
        backgroundColor: const Color(0xFF6366F1),
        icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
        label: Text('Scan / Add', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white)),
      ),
    );
  }

  Widget _buildTopSummaryCards(ExpenseProvider prov) {
    final healthScore = prov.insightsData['health_score'] ?? 88;
    final healthStatus = prov.insightsData['health_status'] ?? 'Healthy';

    return LayoutBuilder(
      builder: (context, constraints) {
        bool isWide = constraints.maxWidth > 600;
        return Flex(
          direction: isWide ? Axis.horizontal : Axis.vertical,
          children: [
            Expanded(
              flex: isWide ? 1 : 0,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: const Color(0xFF4F46E5).withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 6))
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total Spent This Month', style: GoogleFonts.inter(color: Colors.white70, fontSize: 13)),
                    const SizedBox(height: 6),
                    Text(
                      '${prov.currency}${prov.totalSpent.toStringAsFixed(2)}',
                      style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: prov.budgetProgress,
                      backgroundColor: Colors.white24,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        prov.budgetProgress > 0.85 ? Colors.redAccent : const Color(0xFF34D399),
                      ),
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Budget: ${prov.currency}${prov.monthlyBudget.toStringAsFixed(0)}',
                            style: GoogleFonts.inter(color: Colors.white70, fontSize: 12)),
                        Text('Left: ${prov.currency}${prov.remainingBudget.toStringAsFixed(2)}',
                            style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (!isWide) const SizedBox(height: 12),
            if (isWide) const SizedBox(width: 16),
            Expanded(
              flex: isWide ? 1 : 0,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                ),
                child: Row(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 64,
                          height: 64,
                          child: CircularProgressIndicator(
                            value: healthScore / 100.0,
                            strokeWidth: 7,
                            backgroundColor: Colors.white10,
                            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
                          ),
                        ),
                        Text('$healthScore', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('AI Financial Health', style: GoogleFonts.inter(color: Colors.white70, fontSize: 13)),
                        const SizedBox(height: 4),
                        Text(healthStatus, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF34D399))),
                        const SizedBox(height: 4),
                        Text('${prov.expenses.length} Total Transactions', style: GoogleFonts.inter(color: Colors.white54, fontSize: 12)),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAiInsightsBanner(ExpenseProvider prov) {
    final tips = (prov.insightsData['ai_tips'] as List?) ?? ["🎉 Smart AI engine actively monitoring your daily expenses."];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1B4B).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF6366F1).withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Color(0xFF6366F1),
            child: Icon(Icons.auto_awesome, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('24/7 AI Smart Insights', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: const Color(0xFFA5B4FC), fontSize: 14)),
                const SizedBox(height: 2),
                Text(
                  tips.first,
                  style: GoogleFonts.inter(color: Colors.white, fontSize: 13),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Color(0xFFA5B4FC)),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AiChatboxScreen())),
          ),
        ],
      ),
    );
  }

  Widget _buildChartVisualizations(ExpenseProvider prov) {
    final catTotals = prov.categoryTotals;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Spending Analytics (fl_chart)', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('Category')),
                  ButtonSegment(value: 1, label: Text('Weekly')),
                ],
                selected: {_selectedTab},
                onSelectionChanged: (set) {
                  setState(() {
                    _selectedTab = set.first;
                  });
                },
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all(const Color(0xFF0F172A)),
                  foregroundColor: WidgetStateProperty.all(Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 220,
            child: _selectedTab == 0 ? _buildPieChart(catTotals) : _buildBarChart(prov),
          ),
        ],
      ),
    );
  }

  Widget _buildPieChart(Map<String, double> catTotals) {
    if (catTotals.isEmpty) {
      return Center(
        child: Text('No expense data available for chart.', style: GoogleFonts.inter(color: Colors.white54)),
      );
    }

    final totalSum = catTotals.values.fold(0.0, (s, a) => s + a);
    int idx = 0;

    final sections = catTotals.entries.map((entry) {
      final isTouched = idx == _touchedPieIndex;
      final radius = isTouched ? 65.0 : 55.0;
      final color = _getCategoryColor(entry.key);
      final percent = totalSum > 0 ? (entry.value / totalSum * 100).toStringAsFixed(1) : '0';
      idx++;

      return PieChartSectionData(
        color: color,
        value: entry.value,
        title: '$percent%',
        radius: radius,
        titleStyle: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
      );
    }).toList();

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: PieChart(
            PieChartData(
              pieTouchData: PieTouchData(
                touchCallback: (FlTouchEvent event, pieTouchResponse) {
                  setState(() {
                    if (!event.isInterestedForInteractions || pieTouchResponse == null || pieTouchResponse.touchedSection == null) {
                      _touchedPieIndex = -1;
                      return;
                    }
                    _touchedPieIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                  });
                },
              ),
              borderData: FlBorderData(show: false),
              sectionsSpace: 3,
              centerSpaceRadius: 40,
              sections: sections,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: ListView(
            shrinkWrap: true,
            children: catTotals.entries.map((e) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: _getCategoryColor(e.key), shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    Expanded(child: Text(e.key, style: GoogleFonts.inter(fontSize: 12, color: Colors.white70), overflow: TextOverflow.ellipsis)),
                    Text('\$${e.value.toStringAsFixed(0)}', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                  ],
                ),
              );
            }).toList(),
          ),
        )
      ],
    );
  }

  Widget _buildBarChart(ExpenseProvider prov) {
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: 200,
        barTouchData: BarTouchData(enabled: true),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                if (value.toInt() >= 0 && value.toInt() < days.length) {
                  return Text(days[value.toInt()], style: const TextStyle(color: Colors.white70, fontSize: 11));
                }
                return const SizedBox();
              },
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barGroups: [
          _makeBarGroup(0, 45),
          _makeBarGroup(1, 80),
          _makeBarGroup(2, 25),
          _makeBarGroup(3, 110),
          _makeBarGroup(4, 60),
          _makeBarGroup(5, 140),
          _makeBarGroup(6, 95),
        ],
      ),
    );
  }

  BarChartGroupData _makeBarGroup(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: const Color(0xFF6366F1),
          width: 14,
          borderRadius: BorderRadius.circular(6),
        ),
      ],
    );
  }

  Widget _buildRecentTransactionsList(ExpenseProvider prov) {
    if (prov.isLoading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF6366F1)));
    }

    if (prov.expenses.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text('No transactions yet. Tap Scan / Add to log your first expense!', style: GoogleFonts.inter(color: Colors.white54)),
        ),
      );
    }

    final df = DateFormat('MMM dd, yyyy');

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: prov.expenses.length,
      itemBuilder: (context, index) {
        final exp = prov.expenses[index];
        final catColor = _getCategoryColor(exp.categoryName);

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: catColor.withValues(alpha: 0.2),
              child: Icon(Icons.receipt_long_rounded, color: catColor, size: 20),
            ),
            title: Text(exp.title, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white)),
            subtitle: Text('${exp.categoryName} • ${df.format(exp.date)}', style: GoogleFonts.inter(color: Colors.white54, fontSize: 12)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('-${prov.currency}${exp.amount.toStringAsFixed(2)}',
                    style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFFF87171))),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.white38, size: 20),
                  onPressed: () => prov.deleteExpense(exp.id),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openAddExpenseModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddExpenseDialog(),
    );
  }
}
