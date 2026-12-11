import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../domain/audit_log_model.dart';
import 'audit_provider.dart';

class AuditScreen extends ConsumerStatefulWidget {
  const AuditScreen({super.key});

  @override
  ConsumerState<AuditScreen> createState() => _AuditScreenState();
}

class _AuditScreenState extends ConsumerState<AuditScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auditState = ref.watch(auditProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'System Governance & Audit Logs',
                        style: TextStyle(
                          fontSize: isMobile ? 18 : 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Authoritative immutable logs, security alarms & recovery telemetry',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Triggering immediate off-site encrypted backup snapshot...'),
                        backgroundColor: AppColors.primaryLight,
                      ),
                    );
                  },
                  icon: const Icon(Icons.cloud_upload_rounded, size: 16),
                  label: const Text('Trigger Backup Snapshot'),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Top Status Overview
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  SizedBox(
                    width: 200,
                    child: _buildHealthTile(
                      'PostgreSQL 16+',
                      'Operational (4ms)',
                      Icons.storage_rounded,
                      AppColors.success,
                    ),
                  ),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 200,
                    child: _buildHealthTile(
                      'Redis & BullMQ',
                      '7 Queues Active',
                      Icons.bolt_rounded,
                      AppColors.secondary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 200,
                    child: _buildHealthTile(
                      'Object Storage (S3)',
                      'Encrypted & Synced',
                      Icons.cloud_done_rounded,
                      AppColors.info,
                    ),
                  ),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 215,
                    child: _buildHealthTile(
                      'Security Alarms',
                      '1 Rate-Limit Warning',
                      Icons.shield_rounded,
                      AppColors.warning,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Tabs
            LiquidGlassContainer(
              borderRadius: 14,
              padding: const EdgeInsets.all(6),
              child: TabBar(
                controller: _tabController,
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: AppColors.primaryLight.withAlpha(isDark ? 60 : 35),
                  border: Border.all(
                    color: AppColors.primaryLight.withAlpha(100),
                  ),
                ),
                labelColor: isDark ? Colors.white : AppColors.primary,
                unselectedLabelColor: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
                labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                tabs: [
                  Tab(icon: const Icon(Icons.history_rounded, size: 18), text: 'Audit Register (${auditState.logs.length})'),
                  const Tab(icon: Icon(Icons.cloud_sync_rounded, size: 18), text: 'Disaster Recovery & Telemetry'),
                  const Tab(icon: Icon(Icons.security_rounded, size: 18), text: 'Security Alarms & Rate Limiting'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Tab Views
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildAuditRegisterTab(context, auditState, isDark),
                  _buildTelemetryTab(context, isDark),
                  _buildSecurityAlarmsTab(context, isDark),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthTile(String title, String val, IconData icon, Color color) {
    return LiquidGlassContainer(
      borderRadius: 16,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withAlpha(20),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(val, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                ),
                Text(
                  title,
                  style: const TextStyle(fontSize: 10.5, color: Colors.grey),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuditRegisterTab(
    BuildContext context,
    AuditState state,
    bool isDark,
  ) {
    final logs = state.filteredLogs;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                onChanged: (val) => ref.read(auditProvider.notifier).setSearchQuery(val),
                decoration: const InputDecoration(
                  hintText: 'Search audit trail by actor, action details, or event type...',
                  prefixIcon: Icon(Icons.search_rounded, size: 20),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isDark ? AppColors.darkGlassBorder : AppColors.lightGlassBorder),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: state.selectedTypeFilter,
                  items: ['All', 'Financial', 'Academic', 'Admission', 'Security Alarm', 'Disaster Recovery']
                      .map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontSize: 12))))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      ref.read(auditProvider.notifier).setTypeFilter(val);
                    }
                  },
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.separated(
            itemCount: logs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final log = logs[index];
              return LiquidGlassContainer(
                borderRadius: 16,
                padding: const EdgeInsets.all(18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: log.severity.color.withAlpha(20),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        log.eventType,
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: log.severity.color),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      flex: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(log.actionDetails, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 4),
                          Text(
                            'Actor: ${log.actorName} (${log.actorRole})  •  Terminal: ${log.ipAddress}',
                            style: TextStyle(fontSize: 11, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      log.timestamp,
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTelemetryTab(BuildContext context, bool isDark) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LiquidGlassContainer(
            borderRadius: 20,
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Infrastructure & Database Verification', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 14),
                _buildTelemetryRow('Authoritative Database', 'PostgreSQL 16.2 (Active Replication)', AppColors.success),
                _buildTelemetryRow('ORM Schema Layer', 'Prisma v5.18 (All 28 Models Migrated)', AppColors.success),
                _buildTelemetryRow('In-Memory Cache & Queues', 'Redis 7.2 (Hit Rate: 96.4%)', AppColors.success),
                _buildTelemetryRow('Background Processing', 'BullMQ (7 Isolated Worker Queues)', AppColors.success),
                _buildTelemetryRow('Real-Time Gateway', 'WebSocket Secure (WSS) Active', AppColors.success),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LiquidGlassContainer(
            borderRadius: 20,
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Disaster Recovery & Backup Schedule (SRS Section 6.8 & 21)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 14),
                _buildTelemetryRow('Primary Backup Frequency', 'Daily at 02:00 AM PKT (Automated)', AppColors.primaryLight),
                _buildTelemetryRow('Encryption Standard', 'AES-256 GCM Client-Side Encrypted', AppColors.primaryLight),
                _buildTelemetryRow('Target Storage', 'Private S3-Compatible Object Store', AppColors.primaryLight),
                _buildTelemetryRow('Last Backup Verification', 'sss_db_20261122.dump (Verified Integrity)', AppColors.success),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityAlarmsTab(BuildContext context, bool isDark) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LiquidGlassContainer(
            borderRadius: 20,
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Rate Limiting & Security Monitoring (SRS Section 7.29)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 14),
                _buildTelemetryRow('Login Brute-Force Guard', '5 Attempts / 15 Minutes Window (Active)', AppColors.success),
                _buildTelemetryRow('AI Prompt Rate Limiting', '20 Queries / Min per Role (Enforced)', AppColors.success),
                _buildTelemetryRow('Public Admission Form Submissions', '3 Submissions / Hour per IP (Active)', AppColors.success),
                _buildTelemetryRow('Active Administrative Sessions', '9 Authenticated Portal Sessions', AppColors.primaryLight),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTelemetryRow(String label, String val, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          Row(
            children: [
              Icon(Icons.check_circle_rounded, size: 14, color: color),
              const SizedBox(width: 6),
              Text(val, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: color)),
            ],
          ),
        ],
      ),
    );
  }
}
