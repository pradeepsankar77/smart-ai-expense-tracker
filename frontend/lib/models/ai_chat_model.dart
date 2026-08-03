class ChatMessageModel {
  final String id;
  final String sender; // 'user' or 'assistant'
  final String content;
  final DateTime timestamp;
  final List<String>? suggestions;
  final Map<String, dynamic>? chartData;

  ChatMessageModel({
    required this.id,
    required this.sender,
    required this.content,
    required this.timestamp,
    this.suggestions,
    this.chartData,
  });
}
