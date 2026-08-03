import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:frontend/models/expense_model.dart';

class SupabaseService {
  static SupabaseClient get client => Supabase.instance.client;

  static User? get currentUser => client.auth.currentUser;

  // Auth Methods
  static Future<AuthResponse> signUp(String email, String password, String fullName) async {
    return await client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName},
    );
  }

  static Future<AuthResponse> signIn(String email, String password) async {
    return await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  static Future<void> signOut() async {
    await client.auth.signOut();
  }

  // Expense Database Operations
  static Future<List<ExpenseModel>> fetchExpenses() async {
    final userId = currentUser?.id;
    if (userId == null) return _getMockExpenses();

    try {
      final response = await client
          .from('expenses')
          .select('*, categories(name)')
          .eq('user_id', userId)
          .order('date', ascending: false);

      final List data = response as List;
      if (data.isEmpty) {
        return _getMockExpenses();
      }
      return data.map((item) => ExpenseModel.fromJson(item)).toList();
    } catch (e) {
      debugPrint("[Supabase Fetch Error]: $e");
      return _getMockExpenses();
    }
  }

  static Future<ExpenseModel?> addExpense(ExpenseModel expense) async {
    final userId = currentUser?.id ?? "demo_user";
    final Map<String, dynamic> data = expense.toJson();
    data['user_id'] = userId;

    try {
      final response = await client.from('expenses').insert(data).select().single();
      return ExpenseModel.fromJson(response);
    } catch (e) {
      debugPrint("[Supabase Add Error]: $e");
      return expense;
    }
  }

  static Future<void> deleteExpense(String id) async {
    try {
      await client.from('expenses').delete().eq('id', id);
    } catch (e) {
      debugPrint("[Supabase Delete Error]: $e");
    }
  }

  static List<ExpenseModel> _getMockExpenses() {
    final now = DateTime.now();
    return [
      ExpenseModel(
        id: '1',
        userId: 'demo',
        categoryName: 'Food & Dining',
        title: 'Supermarket Grocery Run',
        amount: 84.50,
        date: now.subtract(const Duration(hours: 4)),
        paymentMethod: 'Card',
      ),
      ExpenseModel(
        id: '2',
        userId: 'demo',
        categoryName: 'Transportation',
        title: 'Uber Ride to Downtown',
        amount: 22.80,
        date: now.subtract(const Duration(days: 1)),
        paymentMethod: 'UPI',
      ),
      ExpenseModel(
        id: '3',
        userId: 'demo',
        categoryName: 'Shopping',
        title: 'Wireless Headphones',
        amount: 149.00,
        date: now.subtract(const Duration(days: 2)),
        paymentMethod: 'Card',
      ),
      ExpenseModel(
        id: '4',
        userId: 'demo',
        categoryName: 'Subscriptions',
        title: 'Netflix Premium Monthly',
        amount: 19.99,
        date: now.subtract(const Duration(days: 3)),
        paymentMethod: 'Card',
      ),
      ExpenseModel(
        id: '5',
        userId: 'demo',
        categoryName: 'Bills & Utilities',
        title: 'High-Speed Internet Bill',
        amount: 65.00,
        date: now.subtract(const Duration(days: 4)),
        paymentMethod: 'Bank Transfer',
      ),
      ExpenseModel(
        id: '6',
        userId: 'demo',
        categoryName: 'Entertainment',
        title: 'Cinema Tickets & Snacks',
        amount: 38.50,
        date: now.subtract(const Duration(days: 5)),
        paymentMethod: 'Cash',
      ),
    ];
  }
}
