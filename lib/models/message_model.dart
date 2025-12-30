class MessageModel {
  final int? id;
  final String content;
  final MessageType type;
  final DateTime timestamp;
  final bool isSent;

  MessageModel({
    this.id,
    required this.content,
    required this.type,
    required this.timestamp,
    required this.isSent,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'content': content,
      'type': type.toString().split('.').last,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'isSent': isSent ? 1 : 0,
    };
  }

  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
      id: map['id'] as int?,
      content: map['content'] as String,
      type: MessageType.values.firstWhere(
        (e) => e.toString().split('.').last == map['type'],
        orElse: () => MessageType.text,
      ),
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
      isSent: (map['isSent'] as int) == 1,
    );
  }
}

enum MessageType {
  text,
  image,
  video,
  file,
}

