import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:frontend/providers/ai_chat_provider.dart';
import 'package:frontend/providers/expense_provider.dart';
import 'package:frontend/providers/auth_provider.dart';

class AiChatboxScreen extends StatefulWidget {
  const AiChatboxScreen({super.key});

  @override
  State<AiChatboxScreen> createState() => _AiChatboxScreenState();
}

class _AiChatboxScreenState extends State<AiChatboxScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  void _sendMessage([String? text]) {
    final chatProv = Provider.of<AiChatProvider>(context, listen: false);
    final expenseProv = Provider.of<ExpenseProvider>(context, listen: false);
    final authProv = Provider.of<AuthProvider>(context, listen: false);

    final msgText = text ?? _inputController.text.trim();
    if (msgText.isEmpty) return;

    final expenseMaps = expenseProv.expenses.map((e) => {
      'title': e.title,
      'amount': e.amount,
      'category_name': e.categoryName,
      'date': e.date.toIso8601String(),
    }).toList();

    chatProv.sendMessage(
      msgText,
      userId: authProv.user?.id,
      userName: authProv.user?.userMetadata?['full_name'] ?? 'User',
      expenses: expenseMaps,
      monthlyBudget: expenseProv.monthlyBudget,
    );

    _inputController.clear();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 200), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final chatProv = Provider.of<AiChatProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        elevation: 0,
        title: Row(
          children: [
            const CircleAvatar(
              backgroundColor: Color(0xFF6366F1),
              radius: 18,
              child: Icon(Icons.smart_toy_rounded, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('AI Assistant (24/7)', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
                Row(
                  children: [
                    Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF34D399), shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Text('Active & Connected', style: GoogleFonts.inter(fontSize: 11, color: Colors.white70)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: chatProv.messages.length,
              itemBuilder: (context, index) {
                final msg = chatProv.messages[index];
                final isUser = msg.sender == 'user';
                final timeFormat = DateFormat('hh:mm a');

                return Column(
                  crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!isUser) ...[
                          const CircleAvatar(
                            backgroundColor: Color(0xFF4F46E5),
                            radius: 14,
                            child: Icon(Icons.auto_awesome, size: 14, color: Colors.white),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: isUser ? const Color(0xFF6366F1) : const Color(0xFF1E293B),
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(16),
                                topRight: const Radius.circular(16),
                                bottomLeft: isUser ? const Radius.circular(16) : const Radius.circular(4),
                                bottomRight: isUser ? const Radius.circular(4) : const Radius.circular(16),
                              ),
                              border: isUser ? null : Border.all(color: Colors.white.withValues(alpha: 0.08)),
                            ),
                            child: Text(
                              msg.content,
                              style: GoogleFonts.inter(fontSize: 14, color: Colors.white, height: 1.4),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      timeFormat.format(msg.timestamp),
                      style: GoogleFonts.inter(fontSize: 10, color: Colors.white38),
                    ),
                    if (msg.suggestions != null && msg.suggestions!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: msg.suggestions!.map((suggestion) {
                          return ActionChip(
                            label: Text(suggestion, style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFFA5B4FC))),
                            backgroundColor: const Color(0xFF1E1B4B),
                            side: BorderSide(color: const Color(0xFF6366F1).withValues(alpha: 0.4)),
                            onPressed: () => _sendMessage(suggestion),
                          );
                        }).toList(),
                      )
                    ],
                    const SizedBox(height: 16),
                  ],
                );
              },
            ),
          ),
          if (chatProv.isTyping)
            Padding(
              padding: const EdgeInsets.only(left: 16, bottom: 8),
              child: Row(
                children: [
                  const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF818CF8))),
                  const SizedBox(width: 8),
                  Text('AI Financial Coach is typing...', style: GoogleFonts.inter(color: Colors.white54, fontSize: 12)),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Color(0xFF1E293B),
              border: Border(top: BorderSide(color: Colors.white10)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Ask financial coach, e.g., "Analyze my food spending"...',
                      hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.06),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: const Color(0xFF6366F1),
                  child: IconButton(
                    icon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                    onPressed: () => _sendMessage(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
