import '../domain/audit_log_model.dart';

class AuditMockRepository {
  static List<AuditLogEntry> getInitialLogs() {
    return const [
      AuditLogEntry(
        id: 'aud-001',
        eventType: 'Financial',
        actorName: 'Suleman Sheikh',
        actorRole: 'Accountant',
        actionDetails: 'Payment recorded for Challan #CH-2026-1401 (PKR 8,200) via Bank Deposit.',
        timestamp: '2026-11-23 10:14:22',
        ipAddress: '192.168.1.42 (Bursar Terminal)',
        severity: AuditSeverity.info,
      ),
      AuditLogEntry(
        id: 'aud-002',
        eventType: 'Academic',
        actorName: 'Muhammad Naveed',
        actorRole: 'Teacher',
        actionDetails: 'Daily attendance finalized for Grade 10-A (38 Present, 1 Absent, 1 Late).',
        timestamp: '2026-11-23 09:15:04',
        ipAddress: '192.168.1.18 (Staff Room PC)',
        severity: AuditSeverity.info,
      ),
      AuditLogEntry(
        id: 'aud-003',
        eventType: 'Admission',
        actorName: 'Prof. Tariq Mahmood',
        actorRole: 'Principal',
        actionDetails: 'Granted official institutional admission approval for Subhan Irfan (ADM-2026-0043).',
        timestamp: '2026-11-23 08:45:11',
        ipAddress: '192.168.1.10 (Principal Office)',
        severity: AuditSeverity.info,
      ),
      AuditLogEntry(
        id: 'aud-004',
        eventType: 'Security Alarm',
        actorName: 'System Sentinel',
        actorRole: 'Security Monitor',
        actionDetails: '3 consecutive invalid password attempts on account "librarian@centralmodel.edu.pk". Rate-limit enforced.',
        timestamp: '2026-11-22 23:40:18',
        ipAddress: '182.185.14.92 (External IP)',
        severity: AuditSeverity.warning,
      ),
      AuditLogEntry(
        id: 'aud-005',
        eventType: 'Disaster Recovery',
        actorName: 'BullMQ Worker',
        actorRole: 'Automated Job',
        actionDetails: 'Daily encrypted PostgreSQL database snapshot (gcms_db_20261122.dump) pushed to S3 Private Object Storage.',
        timestamp: '2026-11-22 02:00:00',
        ipAddress: '10.0.0.5 (Backend Node 1)',
        severity: AuditSeverity.info,
      ),
    ];
  }
}
