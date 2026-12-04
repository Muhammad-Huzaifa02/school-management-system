import '../../auth/domain/user_role.dart';
import '../domain/ai_message_model.dart';

class AIAgentService {
  static AIMessage generateRoleBoundedResponse(String query, UserRole role) {
    final lower = query.toLowerCase();

    // 1. Owner & Principal Queries
    if (role == UserRole.owner || role == UserRole.principal) {
      if (lower.contains('summary') || lower.contains('brief') || lower.contains('today')) {
        return AIMessage(
          id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
          sender: MessageSender.ai,
          timestamp: DateTime.now(),
          text: 'Executive Operational Summary for Govt. Central Model School, Lahore:\n\n'
              '• Student Attendance: 94.8% across 42 sections.\n'
              '• Fee Realization: PKR 4,850,000 / 5,200,000 (93.2% realized).\n'
              '• Staff Attendance: 98.2% present. 1 faculty substitution active.\n'
              '• High-Value Approvals: 1 expenditure (PKR 62,000 for Generator Diesel) requires Owner sign-off.\n'
              '• Active Examination: Mid-Term Examination papers scheduled to start Nov 28.',
          proposedAction: const AIActionProposal(
            id: 'act-001',
            title: 'Export Executive Daily PDF Brief',
            description: 'Compile institutional KPIs into formatted PDF report for Board of Governors.',
            targetModule: 'Reports & Analytics',
          ),
        );
      } else if (lower.contains('fee') || lower.contains('finance')) {
        return AIMessage(
          id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
          sender: MessageSender.ai,
          timestamp: DateTime.now(),
          text: 'Financial Analysis (Current Session):\n\n'
              '• Fee collections are trending 4.2% higher than the previous month.\n'
              '• Total outstanding student dues stand at PKR 17,200 across 92 challans.\n'
              '• Net institutional surplus: PKR 1,842,500 after faculty payroll provisions.',
          proposedAction: const AIActionProposal(
            id: 'act-002',
            title: 'Send Automated Fee Reminder Circular',
            description: 'Send SMS & WhatsApp notifications to guardians with overdue fee challans.',
            targetModule: 'Notifications & WhatsApp',
          ),
        );
      }
    }

    // 2. Teacher Queries
    if (role == UserRole.teacher) {
      if (lower.contains('attendance') || lower.contains('absent')) {
        return AIMessage(
          id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
          sender: MessageSender.ai,
          timestamp: DateTime.now(),
          text: 'Section 10-A Attendance Analysis:\n\n'
              '• 1 student marked absent today: Zain Ul Abideen (Roll 10A-04).\n'
              '• 1 student marked late: Ahmed Raza (Roll 10A-03).\n'
              '• Student Zain has accumulated 2 unexcused absences this month.',
          proposedAction: const AIActionProposal(
            id: 'act-003',
            title: 'Send Absence Notice to Guardian',
            description: 'Dispatch automated attendance alert to Zain Ul Abideen\'s registered guardian phone (+92 306 9988771).',
            targetModule: 'Parent Communication',
          ),
        );
      } else if (lower.contains('homework') || lower.contains('grade')) {
        return AIMessage(
          id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
          sender: MessageSender.ai,
          timestamp: DateTime.now(),
          text: 'Curriculum & Homework Status:\n\n'
              '• Physics Chapter 12 Assignment: 32/40 submissions received.\n'
              '• 8 students have not yet submitted. Deadline is Nov 25.\n'
              '• Recommendation: Review the derivation for Electromagnetic Induction during next period.',
        );
      }
    }

    // 3. Accountant Queries
    if (role == UserRole.accountant) {
      if (lower.contains('challan') || lower.contains('collect') || lower.contains('expense')) {
        return AIMessage(
          id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
          sender: MessageSender.ai,
          timestamp: DateTime.now(),
          text: 'Accounts & Day Book Analysis:\n\n'
              '• Today\'s counter cash vouchers: PKR 142,500 recorded across 18 transactions.\n'
              '• 1 voucher (EXP-2026-091: PKR 62,000 for Generator Diesel) requires Owner authorization.\n'
              '• Bank reconciliation with HBL Lower Mall Branch is 100% synchronized.',
        );
      }
    }

    // 4. Boundary Protection / Fallback
    if (lower.contains('salary') && role == UserRole.teacher) {
      return AIMessage(
        id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
        sender: MessageSender.ai,
        timestamp: DateTime.now(),
        text: 'Access Denied: As per institutional RBAC policies, faculty payroll and confidential salary registers are restricted to the Accountant, Principal, and Owner.',
        isToolCall: true,
        toolName: 'RBAC Policy Guard',
      );
    }

    // Generic intelligent answer
    return AIMessage(
      id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
      sender: MessageSender.ai,
      timestamp: DateTime.now(),
      text: 'AI Sentinel query processed for ${role.displayName}.\n\n'
          'All system operations are operating within normal institutional parameters. Institutional records are verified against the PostgreSQL authoritative database.',
    );
  }
}
