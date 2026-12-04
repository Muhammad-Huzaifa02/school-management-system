import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/settings/app_settings_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../../auth/domain/user_role.dart';
import '../../auth/presentation/auth_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late TextEditingController _schoolNameCtrl;
  late TextEditingController _sessionCtrl;
  late TextEditingController _thresholdCtrl;
  late TextEditingController _lateFineCtrl;

  @override
  void initState() {
    super.initState();
    final cfg = ref.read(schoolConfigProvider);
    _schoolNameCtrl = TextEditingController(text: cfg.schoolName);
    _sessionCtrl = TextEditingController(text: cfg.academicSession);
    _thresholdCtrl = TextEditingController(
        text: cfg.expenseOwnerThresholdPkr.toStringAsFixed(0));
    _lateFineCtrl =
        TextEditingController(text: cfg.defaultLateFinePkr.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _schoolNameCtrl.dispose();
    _sessionCtrl.dispose();
    _thresholdCtrl.dispose();
    _lateFineCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(schoolConfigProvider);
    final auth = ref.watch(authProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canEditPolicies = auth.user?.role == UserRole.owner ||
        auth.user?.role == UserRole.principal;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      config.tr(
                        'School Configuration & Preferences',
                        'اسکول کی ترتیبات اور پالیسیاں',
                      ),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tenant: ${config.tenantSlug} • Campus Master Data & Thresholds',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              LiquidGlassBadge(
                label: config.isBackendOnline
                    ? 'NestJS API Connected (${config.tenantSlug})'
                    : 'Offline Demo Mode (${config.tenantSlug})',
                color: config.isBackendOnline
                    ? AppColors.success
                    : AppColors.warning,
                icon: config.isBackendOnline
                    ? Icons.cloud_done_rounded
                    : Icons.cloud_off_rounded,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Interface & Localization
          LiquidGlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Interface & Localization (SRS Section 26)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Dark Glass Mode',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text(
                      'Switch between Light Frost and Dark Obsidian Liquid Glass'),
                  value: themeMode == ThemeMode.dark,
                  onChanged: (_) =>
                      ref.read(themeModeProvider.notifier).toggleTheme(),
                ),
                const Divider(),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Urdu Language Mode (اردو)',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text(
                      'Toggle bilingual portal headings between English & Urdu'),
                  value: config.isUrdu,
                  onChanged: (_) =>
                      ref.read(schoolConfigProvider.notifier).toggleLanguage(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Policy Thresholds & Campus Info
          LiquidGlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Institutional Policy Thresholds',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (!canEditPolicies)
                      const LiquidGlassBadge(
                        label: 'Read Only (Owner/Principal)',
                        color: AppColors.warning,
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _schoolNameCtrl,
                  enabled: canEditPolicies,
                  decoration: const InputDecoration(
                    labelText: 'Institution Name',
                    prefixIcon: Icon(Icons.school_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _sessionCtrl,
                        enabled: canEditPolicies,
                        decoration: const InputDecoration(
                          labelText: 'Active Academic Session',
                          prefixIcon: Icon(Icons.calendar_today_rounded),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: TextField(
                        controller: _thresholdCtrl,
                        enabled: canEditPolicies,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Owner Expense Threshold (PKR)',
                          prefixIcon: Icon(Icons.verified_user_rounded),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _lateFineCtrl,
                  enabled: canEditPolicies,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Default Fee Late Fine (PKR)',
                    prefixIcon: Icon(Icons.payments_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('WhatsApp Cloud Alerts'),
                  subtitle:
                      const Text('Automated fee & attendance alerts to guardians'),
                  value: config.whatsappEnabled,
                  onChanged: canEditPolicies
                      ? (v) => ref
                          .read(schoolConfigProvider.notifier)
                          .updateSettings(whatsappEnabled: v)
                      : null,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Institutional Email Dispatch'),
                  subtitle: const Text(
                      'Send monthly challan PDFs and report cards via SMTP'),
                  value: config.emailEnabled,
                  onChanged: canEditPolicies
                      ? (v) => ref
                          .read(schoolConfigProvider.notifier)
                          .updateSettings(emailEnabled: v)
                      : null,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => ref
                          .read(schoolConfigProvider.notifier)
                          .fetchFromBackend(),
                      icon: const Icon(Icons.sync_rounded, size: 18),
                      label: const Text('Test Backend Sync'),
                    ),
                    if (canEditPolicies) ...[
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: () async {
                          final ok = await ref
                              .read(schoolConfigProvider.notifier)
                              .updateSettings(
                                schoolName: _schoolNameCtrl.text.trim(),
                                academicSession: _sessionCtrl.text.trim(),
                                expenseOwnerThresholdPkr:
                                    double.tryParse(_thresholdCtrl.text) ??
                                        50000,
                                defaultLateFinePkr:
                                    double.tryParse(_lateFineCtrl.text) ?? 300,
                              );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  ok
                                      ? 'Configuration saved to PostgreSQL database.'
                                      : 'Configuration updated locally (Offline Demo Mode).',
                                ),
                                backgroundColor: AppColors.success,
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.save_rounded, size: 18),
                        label: const Text('Save Policy Settings'),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
