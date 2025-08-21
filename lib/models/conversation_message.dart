class ConversationMessage {
  final String id;
  final String text;
  final String speaker;
  final DateTime timestamp;
  final bool isFromUser;
  final MessageType type;

  ConversationMessage({
    required this.id,
    required this.text,
    required this.speaker,
    required this.timestamp,
    required this.isFromUser,
    required this.type,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'speaker': speaker,
        'timestamp': timestamp.toIso8601String(),
        'isFromUser': isFromUser,
        'type': type.toString(),
      };

  factory ConversationMessage.fromJson(Map<String, dynamic> json) =>
      ConversationMessage(
        id: json['id'],
        text: json['text'],
        speaker: json['speaker'],
        timestamp: DateTime.parse(json['timestamp']),
        isFromUser: json['isFromUser'],
        type: MessageType.values.firstWhere(
          (e) => e.toString() == json['type'],
          orElse: () => MessageType.speech,
        ),
      );
}

enum MessageType {
  speech,
  text,
  signLanguage,
}