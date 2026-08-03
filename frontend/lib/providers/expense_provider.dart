import 'package:flutter/material.dart';
import 'package:frontend/models/expense_model.dart';
import 'package:frontend/services/supabase_service.dart';
import 'package:frontend/services/backend_api_service.dart';

class ExpenseProvider extends ChangeNotifier {
  List<ExpenseModel> _expenses = [];
  bool _isLoading = false;
  double _monthlyBudget = 3000.0;
  final String _currency = "\$";
  Map<String, dynamic> _insightsData = {};

  List<ExpenseModel> get expenses => _expenses;
  bool get isLoading => _isLoading;
  double get monthlyBudget => _monthlyBudget;
  String get currency => _currency;
  Map<String, dynamic> get insightsData => _insightsData;

  double get totalSpent => _expenses.fold(0.0, (sum, item) => sum + item.amount);
  double get remainingBudget => (_monthlyBudget - totalSpent).clamp(0.0, double.infinity);
  double get budgetProgress => _monthlyBudget > 0 ? (totalSpent / _monthlyBudget).clamp(0.0, 1.0) : 0.0;

  Map<String, double> get categoryTotals {
    final Map<String, double> totals = {};
    for (var exp in _expenses) {
      totals[exp.categoryName] = (totals[exp.categoryName] ?? 0.0) + exp.amount;
    }
    return totals;
  }

  ExpenseProvider() {
    loadExpenses();
  }

  Future<void> loadExpenses() async {
    _isLoading = true;
    notifyListeners();

    _expenses = await SupabaseService.fetchExpenses();
    await fetchInsights();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addExpense(ExpenseModel expense) async {
    final newExp = await SupabaseService.addExpense(expense);
    if (newExp != null) {
      _expenses.insert(0, newExp);
      notifyListeners();
      fetchInsights();
    }
  }

  Future<void> deleteExpense(String id) async {
    await SupabaseService.deleteExpense(id);
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
    fetchInsights();
  }

  void updateMonthlyBudget(double newBudget) {
    _monthlyBudget = newBudget;
    notifyListeners();
    fetchInsights();
  }

  Future<void> fetchInsights() async {
    final expenseMaps = _expenses.map((e) => {
      'title': e.title,
      'amount': e.amount,
      'category_name': e.categoryName,
      'date': e.date.toIso8601String(),
    }).toList();

    _insightsData = await BackendApiService.getInsights(
      expenses: expenseMaps,
      monthlyBudget: _monthlyBudget,
      currency: _currency,
    );
    notifyListeners();
  }
}
