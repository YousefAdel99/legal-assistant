enum Sender { user, bot }

class ChatMessage {
  final String text;
  final Sender sender;
  final DateTime timestamp;
  final List<String>? attachmentUrls; // URLs of uploaded files (from server)
  final List<String>? localAttachmentPaths; // local paths before upload

  ChatMessage({
    required this.text,
    required this.sender,
    required this.timestamp,
    this.attachmentUrls,
    this.localAttachmentPaths,
  });

  factory ChatMessage.user(String text, {List<String>? localPaths}) {
    return ChatMessage(
      text: text,
      sender: Sender.user,
      timestamp: DateTime.now(),
      localAttachmentPaths: localPaths,
    );
  }

  factory ChatMessage.bot(String text) {
    return ChatMessage(
      text: text,
      sender: Sender.bot,
      timestamp: DateTime.now(),
    );
  }

  ChatMessage copyWith({
    String? text,
    Sender? sender,
    DateTime? timestamp,
    List<String>? attachmentUrls,
    List<String>? localAttachmentPaths,
  }) {
    return ChatMessage(
      text: text ?? this.text,
      sender: sender ?? this.sender,
      timestamp: timestamp ?? this.timestamp,
      attachmentUrls: attachmentUrls ?? this.attachmentUrls,
      localAttachmentPaths: localAttachmentPaths ?? this.localAttachmentPaths,
    );
  }
}