import 'package:flutter/material.dart';
import 'package:frontend/models/ai_chat_model.dart';
import 'package:frontend/services/backend_api_service.dart';

class AiChatProvider extends ChangeNotifier {
  final List<ChatMessageModel> _messages = [];
  bool _isTyping = false;

  List<ChatMessageModel> get messages => _messages;
  bool get isTyping => _isTyping;

  AiChatProvider() {
    // Initial welcome message
    _messages.add(
      ChatMessageModel(
        id: 'welcome',
        sender: 'assistant',
        content: 'Hi! I am your 24/7 Smart AI Financial Advisor 🤖. Ask me anything about your spending, budget, or financial tips!',
        timestamp: DateTime.now(),
        suggestions: ['Summarize my spending', 'Category breakdown', 'How can I save money?'],
      ),
    );
  }

  Future<void> sendMessage(String text, {
    String? userId,
    String? userName,
    List<Map<String, dynamic>>? expenses,
    double monthlyBudget = 3000.0,
  }) async {
    if (text.trim().isEmpty) return;

    final userMsg = ChatMessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sender: 'user',
      content: text,
      timestamp: DateTime.now(),
    );

    _messages.add(userMsg);
    _isTyping = true;
    notifyListeners();

    final response = await BackendApiService.sendChatMessage(
      message: text,
      userId: userId,
      userName: userName,
      expenses: expenses,
      monthlyBudget: monthlyBudget,
    );

    final assistantMsg = ChatMessageModel(
      id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
      sender: 'assistant',
      content: response['reply'] ?? 'Here is your analysis!',
      timestamp: DateTime.now(),
      suggestions: List<String>.from(response['suggestions'] ?? []),
      chartData: response['chart_data'],
    );

    _messages.add(assistantMsg);
    _isTyping = false;
    notifyListeners();
  }
}
