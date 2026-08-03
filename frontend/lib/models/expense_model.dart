class ExpenseModel {
  final String id;
  final String userId;
  final String? categoryId;
  final String categoryName;
  final String title;
  final double amount;
  final DateTime date;
  final String? notes;
  final String paymentMethod;
  final String? receiptUrl;
  final bool isAiLogged;

  ExpenseModel({
    required this.id,
    required this.userId,
    this.categoryId,
    this.categoryName = 'Uncategorized',
    required this.title,
    required this.amount,
    required this.date,
    this.notes,
    this.paymentMethod = 'Card',
    this.receiptUrl,
    this.isAiLogged = false,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    String catName = 'Uncategorized';
    if (json['categories'] != null && json['categories'] is Map) {
      catName = json['categories']['name'] ?? 'Uncategorized';
    } else if (json['category_name'] != null) {
      catName = json['category_name'];
    }

    return ExpenseModel(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      categoryId: json['category_id'],
      categoryName: catName,
      title: json['title'] ?? 'Expense',
      amount: (json['amount'] is num) ? (json['amount'] as num).toDouble() : 0.0,
      date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
      notes: json['notes'],
      paymentMethod: json['payment_method'] ?? 'Card',
      receiptUrl: json['receipt_url'],
      isAiLogged: json['is_ai_logged'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'category_id': categoryId,
      'title': title,
      'amount': amount,
      'date': date.toIso8601String(),
      'notes': notes,
      'payment_method': paymentMethod,
      'receipt_url': receiptUrl,
      'is_ai_logged': isAiLogged,
    };
  }
}
