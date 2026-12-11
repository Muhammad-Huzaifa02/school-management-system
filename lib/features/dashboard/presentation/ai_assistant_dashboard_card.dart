import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../../auth/domain/user_model.dart';
import '../../auth/domain/user_role.dart';
import '../../ai_assistant/domain/ai_message_model.dart';
import '../../ai_assistant/presentation/ai_assistant_provider.dart';

/// ChatGPT-Style Modern AI Assistant Card for User Dashboards.
class AIAssistantDashboardCard extends ConsumerStatefulWidget {
  final UserModel user;
  final bool isDark;

  const AIAssistantDashboardCard({
    super.key,
    required this.user,
    required this.isDark,
  });

  @override
  ConsumerState<AIAssistantDashboardCard> createState() =>
      _AIAssistantDashboardCardState();
}

class _AIAssistantDashboardCardState
    extends ConsumerState<AIAssistantDashboardCard> {
  final _promptController = TextEditingController();
  final ScrollController _chatScrollController = ScrollController();

  @override
  void dispose() {
    _promptController.dispose();
    _chatScrollController.dispose();
    super.dispose();
  }

  void _sendQuery(String text) {
    if (text.trim().isEmpty) return;
    ref
        .read(aiAssistantProvider.notifier)
        .sendMessage(text.trim(), widget.user.role);
    _promptController.clear();

    Future.delayed(const Duration(milliseconds: 200), () {
      if (_chatScrollController.hasClients) {
        _chatScrollController.animateTo(
          _chatScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final aiState = ref.watch(aiAssistantProvider);
    final prompts = _getPromptsForRole(widget.user.role);

    return LiquidGlassContainer(
      borderRadius: 20,
      padding: const EdgeInsets.all(20),
      surfaceColor: const Color(0xFF10A37F).withAlpha(widget.isDark ? 25 : 12),
      borderColor: const Color(0xFF10A37F).withAlpha(widget.isDark ? 70 : 45),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ChatGPT-Style Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF10A37F), Color(0xFF6366F1)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF10A37F).withAlpha(60),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.psychology_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'AI Assistant',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10A37F).withAlpha(30),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF10A37F).withAlpha(80),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
                                radius: 3,
                                backgroundColor: Color(0xFF10A37F),
                              ),
                              SizedBox(width: 5),
                              Text(
                                'GPT-4o Bounded',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF10A37F),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Operational intelligence for ${widget.user.name} (${widget.user.role.displayName})',
                      style: TextStyle(
                        fontSize: 11,
                        color: widget.isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Conversation Thread Box (If messages exist)
          if (aiState.messages.isNotEmpty) ...[
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 180),
              child: ListView.builder(
                controller: _chatScrollController,
                shrinkWrap: true,
                itemCount: aiState.messages.length,
                itemBuilder: (context, index) {
                  final msg = aiState.messages[index];
                  final isUser = msg.sender == MessageSender.user;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isUser
                          ? AppColors.primaryLight
                              .withAlpha(widget.isDark ? 40 : 25)
                          : const Color(0xFF10A37F)
                              .withAlpha(widget.isDark ? 35 : 20),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isUser
                            ? AppColors.primaryLight.withAlpha(60)
                            : const Color(0xFF10A37F).withAlpha(50),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          isUser
                              ? Icons.account_circle_rounded
                              : Icons.auto_awesome_rounded,
                          size: 16,
                          color: isUser
                              ? AppColors.primaryLight
                              : const Color(0xFF10A37F),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            msg.text,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight:
                                  isUser ? FontWeight.w600 : FontWeight.w400,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Quick Prompt Chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: prompts.map((promptText) {
              return InkWell(
                onTap: () => _sendQuery(promptText),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: widget.isDark
                        ? Colors.white.withAlpha(12)
                        : Colors.white.withAlpha(200),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF10A37F)
                          .withAlpha(widget.isDark ? 50 : 35),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        size: 13,
                        color: Color(0xFF10A37F),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        promptText,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          // Modern ChatGPT Input Bar
          Container(
            decoration: BoxDecoration(
              color: widget.isDark
                  ? Colors.white.withAlpha(12)
                  : Colors.white.withAlpha(220),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFF10A37F)
                    .withAlpha(widget.isDark ? 60 : 40),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _promptController,
                    onSubmitted: _sendQuery,
                    style: const TextStyle(fontSize: 12.5),
                    decoration: const InputDecoration(
                      hintText: 'Message AI Assistant...',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.send_rounded,
                    size: 18,
                    color: Color(0xFF10A37F),
                  ),
                  onPressed: () => _sendQuery(_promptController.text),
                  tooltip: 'Send Prompt',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<String> _getPromptsForRole(UserRole role) {
    switch (role) {
      case UserRole.teacher:
        return [
          'Lesson plan for Grade 10 Physics',
          'Pending homework submissions',
          'Today class attendance rate',
        ];
      case UserRole.accountant:
        return [
          'Monthly fee collection status PKR',
          'Pending unpaid fee challans',
          'Expense voucher approvals',
        ];
      case UserRole.librarian:
        return [
          'Library overdue book alerts',
          'Total cataloged book volumes',
        ];
      case UserRole.transportManager:
        return [
          'Fleet bus route utilization',
          'Vehicle fitness & fuel logs',
        ];
      default:
        return [
          'Institutional operational summary',
          'Fee recovery percentage',
          'Attendance alerts < 75%',
        ];
    }
  }
}
