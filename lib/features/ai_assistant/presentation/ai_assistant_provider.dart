import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/domain/user_role.dart';
import '../domain/ai_message_model.dart';
import '../data/ai_agent_service.dart';

class AIAssistantState {
  final List<AIMessage> messages;
  final bool isThinking;

  const AIAssistantState({
    required this.messages,
    this.isThinking = false,
  });

  AIAssistantState copyWith({
    List<AIMessage>? messages,
    bool? isThinking,
  }) {
    return AIAssistantState(
      messages: messages ?? this.messages,
      isThinking: isThinking ?? this.isThinking,
    );
  }
}

class AIAssistantNotifier extends StateNotifier<AIAssistantState> {
  AIAssistantNotifier()
      : super(AIAssistantState(
          messages: [
            AIMessage(
              id: 'init-001',
              sender: MessageSender.ai,
              timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
              text: 'Welcome to the Autonomous Governed AI Sentinel for Govt. Central Model School, Lahore.\n\n'
                  'I am connected to the school\'s central database with strict Role-Based Access Control (RBAC). What operational intelligence can I retrieve for you today?',
            ),
          ],
        ));

  Future<void> sendMessage(String text, UserRole role) async {
    final userMsg = AIMessage(
      id: 'usr-${DateTime.now().millisecondsSinceEpoch}',
      text: text,
      sender: MessageSender.user,
      timestamp: DateTime.now(),
    );

    state = state.copyWith(
      messages: [...state.messages, userMsg],
      isThinking: true,
    );

    await Future.delayed(const Duration(milliseconds: 600));

    final aiResponse = AIAgentService.generateRoleBoundedResponse(text, role);

    state = state.copyWith(
      messages: [...state.messages, aiResponse],
      isThinking: false,
    );
  }

  void executeAction(String actionId) {
    final updated = state.messages.map((m) {
      if (m.proposedAction?.id == actionId) {
        return AIMessage(
          id: m.id,
          text: m.text,
          sender: m.sender,
          timestamp: m.timestamp,
          isToolCall: m.isToolCall,
          toolName: m.toolName,
          proposedAction: m.proposedAction!.copyWith(isExecuted: true),
        );
      }
      return m;
    }).toList();

    final confirmationMsg = AIMessage(
      id: 'sys-${DateTime.now().millisecondsSinceEpoch}',
      text: 'Human-in-the-loop confirmation received. Action successfully executed and logged to the central audit register.',
      sender: MessageSender.system,
      timestamp: DateTime.now(),
    );

    state = state.copyWith(messages: [...updated, confirmationMsg]);
  }
}

final aiAssistantProvider =
    StateNotifierProvider<AIAssistantNotifier, AIAssistantState>((ref) {
  return AIAssistantNotifier();
});
