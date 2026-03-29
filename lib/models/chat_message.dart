class ChatMessage {
  final String role; // user / assistant
  final String content;
  final bool isTyping;

  ChatMessage({
    required this.role,
    required this.content,
    this.isTyping = false,
  });

  Map<String, dynamic> toJson() => {
        'role': role,
        'content': content,
        'isTyping': isTyping,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      role: json['role'] ?? 'assistant',
      content: json['content'] ?? '',
      isTyping: json['isTyping'] ?? false,
    );
  }
}