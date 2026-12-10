import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../../auth/domain/user_role.dart';
import '../../auth/presentation/auth_provider.dart';
import '../domain/ai_message_model.dart';
import 'ai_assistant_provider.dart';

class AIAssistantScreen extends ConsumerStatefulWidget {
  const AIAssistantScreen({super.key});

  @override
  ConsumerState<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends ConsumerState<AIAssistantScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendQuery(String text) {
    if (text.trim().isEmpty) return;
    final user = ref.read(authProvider).user;
    final role = user?.role ?? UserRole.principal;

    ref.read(aiAssistantProvider.notifier).sendMessage(text.trim(), role);
    _inputController.clear();

    Future.delayed(const Duration(milliseconds: 150), () {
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
    final authUser = ref.watch(authProvider).user;
    final aiState = ref.watch(aiAssistantProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final role = authUser?.role ?? UserRole.principal;

    final isMobile = ResponsiveLayout.isMobile(context);
    final isTablet = ResponsiveLayout.isTablet(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 12.0 : (isTablet ? 18.0 : 24.0),
          vertical: isMobile ? 12.0 : 20.0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withAlpha(25),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.auto_awesome_rounded, color: AppColors.accent, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'AI Sentinel Assistant',
                              style: TextStyle(
                                fontSize: isMobile ? 18 : 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Role-bounded operational reasoning • Swiss Science School',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                LiquidGlassBadge(
                  label: '${role.displayName} Scope (Level ${role.authorityLevel})',
                  color: role.color,
                  icon: Icons.shield_rounded,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Prompt Suggestions Bar
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildPromptChip('Generate today\'s executive brief'),
                  const SizedBox(width: 8),
                  _buildPromptChip('Check student attendance anomalies'),
                  const SizedBox(width: 8),
                  _buildPromptChip('Analyze fee recovery trends'),
                  const SizedBox(width: 8),
                  _buildPromptChip('Audit high-value expenditures'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Main Chat Stream
            Expanded(
              child: LiquidGlassContainer(
                borderRadius: 20,
                padding: const EdgeInsets.all(20),
                child: ListView.separated(
                  controller: _scrollController,
                  itemCount: aiState.messages.length + (aiState.isThinking ? 1 : 0),
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    if (index == aiState.messages.length) {
                      return _buildThinkingBubble(isDark);
                    }
                    final msg = aiState.messages[index];
                    return _buildMessageBubble(context, msg, isDark);
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Chat Input Bar
            LiquidGlassContainer(
              borderRadius: 16,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      onSubmitted: _sendQuery,
                      decoration: const InputDecoration(
                        hintText: 'Ask AI Sentinel (e.g. summarize daily operations, fee recovery, or attendance)...',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        fillColor: Colors.transparent,
                        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => _sendQuery(_inputController.text),
                    icon: const Icon(Icons.arrow_upward_rounded, color: AppColors.accent),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.accent.withAlpha(30),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromptChip(String text) {
    return InkWell(
      onTap: () => _sendQuery(text),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.accent.withAlpha(20),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.accent.withAlpha(50)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.flash_on_rounded, size: 13, color: AppColors.accent),
            const SizedBox(width: 6),
            Text(text, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.accent)),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(BuildContext context, AIMessage msg, bool isDark) {
    if (msg.sender == MessageSender.system) {
      return Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.success.withAlpha(20),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.success.withAlpha(60)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.verified_user_rounded, color: AppColors.success, size: 16),
              const SizedBox(width: 8),
              Flexible(child: Text(msg.text, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.success))),
            ],
          ),
        ),
      );
    }

    final isUser = msg.sender == MessageSender.user;

    return Row(
      mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!isUser) ...[
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.accent.withAlpha(30),
            child: const Icon(Icons.auto_awesome_rounded, color: AppColors.accent, size: 16),
          ),
          const SizedBox(width: 12),
        ],
        Flexible(
          child: Column(
            crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isUser
                      ? AppColors.primaryLight
                      : (isDark ? const Color(0xFF1E293B) : Colors.white),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(10),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  msg.text,
                  style: TextStyle(
                    fontSize: 13,
                    color: isUser ? Colors.white : (isDark ? Colors.white : Colors.black87),
                    height: 1.4,
                  ),
                ),
              ),

              // Human-in-the-loop Proposed Action Card
              if (msg.proposedAction != null) ...[
                const SizedBox(height: 8),
                _buildProposedActionCard(context, msg.proposedAction!),
              ],
            ],
          ),
        ),
        if (isUser) const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildProposedActionCard(BuildContext context, AIActionProposal action) {
    return Container(
      width: 420,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.accent.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.accent.withAlpha(80)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bolt_rounded, color: AppColors.accent, size: 18),
              const SizedBox(width: 8),
              Text(
                'AI Proposed Workflow: ${action.title}',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.accent),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(action.description, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          const SizedBox(height: 10),
          if (!action.isExecuted)
            ElevatedButton.icon(
              onPressed: () {
                ref.read(aiAssistantProvider.notifier).executeAction(action.id);
              },
              icon: const Icon(Icons.check_circle_rounded, size: 14),
              label: const Text('Execute Action (Human Confirmation)', style: TextStyle(fontSize: 11)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            )
          else
            const Row(
              children: [
                Icon(Icons.check_circle_rounded, size: 14, color: AppColors.success),
                SizedBox(width: 6),
                Text('Action Executed & Audited', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.success)),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildThinkingBubble(bool isDark) {
    return Row(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: AppColors.accent.withAlpha(30),
          child: const Icon(Icons.auto_awesome_rounded, color: AppColors.accent, size: 16),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accent),
              ),
              SizedBox(width: 10),
              Text('Checking RBAC policy & querying PostgreSQL...', style: TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
        ),
      ],
    );
  }
}
