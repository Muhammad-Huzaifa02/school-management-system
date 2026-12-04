enum MessageSender { user, ai, system }

class AIMessage {
  final String id;
  final String text;
  final MessageSender sender;
  final DateTime timestamp;
  final AIActionProposal? proposedAction;
  final bool isToolCall;
  final String? toolName;

  const AIMessage({
    required this.id,
    required this.text,
    required this.sender,
    required this.timestamp,
    this.proposedAction,
    this.isToolCall = false,
    this.toolName,
  });
}

class AIActionProposal {
  final String id;
  final String title;
  final String description;
  final String targetModule;
  final bool isExecuted;

  const AIActionProposal({
    required this.id,
    required this.title,
    required this.description,
    required this.targetModule,
    this.isExecuted = false,
  });

  AIActionProposal copyWith({
    String? id,
    String? title,
    String? description,
    String? targetModule,
    bool? isExecuted,
  }) {
    return AIActionProposal(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      targetModule: targetModule ?? this.targetModule,
      isExecuted: isExecuted ?? this.isExecuted,
    );
  }
}
