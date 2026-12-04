import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/app_config.dart';
import '../network/api_client.dart';

enum AppLanguage { en, ur }

class SchoolConfigState {
  final String tenantSlug;
  final String schoolName;
  final String tagline;
  final String campusCode;
  final String address;
  final String phone;
  final String email;
  final String primaryColorHex;
  final String currencyCode;
  final String timezone;
  final String? logoUrl;
  final String academicSession;
  final double expenseOwnerThresholdPkr;
  final double defaultLateFinePkr;
  final int challanDueDayOfMonth;
  final AppLanguage language;
  final bool whatsappEnabled;
  final bool emailEnabled;
  final bool isBackendOnline;
  final bool isSyncing;

  const SchoolConfigState({
    this.tenantSlug = AppConfig.defaultTenantSlug,
    this.schoolName = AppConfig.defaultSchoolName,
    this.tagline = AppConfig.defaultTagline,
    this.campusCode = 'SSS-MAIN-01',
    this.address = 'Main Campus',
    this.phone = '+92 51 0000100',
    this.email = 'info@swissscienceschool.edu.pk',
    this.primaryColorHex = '#1E3A8A',
    this.currencyCode = 'PKR',
    this.timezone = 'Asia/Karachi',
    this.logoUrl,
    this.academicSession = '2026-2027',
    this.expenseOwnerThresholdPkr = 50000,
    this.defaultLateFinePkr = 300,
    this.challanDueDayOfMonth = 10,
    this.language = AppLanguage.en,
    this.whatsappEnabled = true,
    this.emailEnabled = true,
    this.isBackendOnline = false,
    this.isSyncing = false,
  });

  bool get isUrdu => language == AppLanguage.ur;

  SchoolConfigState copyWith({
    String? tenantSlug,
    String? schoolName,
    String? tagline,
    String? campusCode,
    String? address,
    String? phone,
    String? email,
    String? primaryColorHex,
    String? currencyCode,
    String? timezone,
    String? logoUrl,
    String? academicSession,
    double? expenseOwnerThresholdPkr,
    double? defaultLateFinePkr,
    int? challanDueDayOfMonth,
    AppLanguage? language,
    bool? whatsappEnabled,
    bool? emailEnabled,
    bool? isBackendOnline,
    bool? isSyncing,
  }) {
    return SchoolConfigState(
      tenantSlug: tenantSlug ?? this.tenantSlug,
      schoolName: schoolName ?? this.schoolName,
      tagline: tagline ?? this.tagline,
      campusCode: campusCode ?? this.campusCode,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      primaryColorHex: primaryColorHex ?? this.primaryColorHex,
      currencyCode: currencyCode ?? this.currencyCode,
      timezone: timezone ?? this.timezone,
      logoUrl: logoUrl ?? this.logoUrl,
      academicSession: academicSession ?? this.academicSession,
      expenseOwnerThresholdPkr:
          expenseOwnerThresholdPkr ?? this.expenseOwnerThresholdPkr,
      defaultLateFinePkr: defaultLateFinePkr ?? this.defaultLateFinePkr,
      challanDueDayOfMonth: challanDueDayOfMonth ?? this.challanDueDayOfMonth,
      language: language ?? this.language,
      whatsappEnabled: whatsappEnabled ?? this.whatsappEnabled,
      emailEnabled: emailEnabled ?? this.emailEnabled,
      isBackendOnline: isBackendOnline ?? this.isBackendOnline,
      isSyncing: isSyncing ?? this.isSyncing,
    );
  }

  /// Bilingual label helper (English & Urdu support)
  String tr(String enText, String urText) => isUrdu ? urText : enText;
}

class SchoolConfigNotifier extends StateNotifier<SchoolConfigState> {
  final ApiClient _api;

  SchoolConfigNotifier(this._api, {bool autoSync = true})
      : super(SchoolConfigState(tenantSlug: _api.tenantSlug)) {
    if (autoSync) {
      fetchFromBackend();
    }
  }

  double? _parseNum(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  Future<bool> switchTenant(String slug) async {
    final normalized = slug.trim().toLowerCase();
    if (normalized.isEmpty) return false;
    _api.setTenantSlug(normalized);
    state = state.copyWith(tenantSlug: normalized, isSyncing: true);

    final brandingRes = await _api.get('/tenants/resolve/$normalized');
    if (brandingRes.success && brandingRes.data is Map<String, dynamic>) {
      final b = brandingRes.data as Map<String, dynamic>;
      state = state.copyWith(
        tenantSlug: b['slug']?.toString() ?? normalized,
        schoolName: b['schoolName']?.toString() ?? state.schoolName,
        tagline: b['tagline']?.toString() ?? state.tagline,
        campusCode: b['campusCode']?.toString() ?? state.campusCode,
        primaryColorHex:
            b['primaryColorHex']?.toString() ?? state.primaryColorHex,
        currencyCode: b['currencyCode']?.toString() ?? state.currencyCode,
        timezone: b['timezone']?.toString() ?? state.timezone,
        logoUrl: b['logoUrl']?.toString(),
        language:
            b['defaultLanguage'] == 'UR' ? AppLanguage.ur : AppLanguage.en,
        isBackendOnline: true,
      );
      await fetchFromBackend();
      return true;
    }

    // Offline known tenant preview fallback
    if (normalized == 'gcms-lahore') {
      state = state.copyWith(
        schoolName: 'Govt. Central Model School, Lahore',
        campusCode: 'GCMS-LHR-01',
        email: 'info@gcms.edu.pk',
        isBackendOnline: false,
        isSyncing: false,
      );
    } else if (normalized == 'swiss-science') {
      state = state.copyWith(
        schoolName: AppConfig.defaultSchoolName,
        campusCode: 'SSS-MAIN-01',
        email: 'info@swissscienceschool.edu.pk',
        isBackendOnline: false,
        isSyncing: false,
      );
    } else {
      state = state.copyWith(isBackendOnline: false, isSyncing: false);
    }
    return false;
  }

  Future<void> fetchFromBackend() async {
    state = state.copyWith(isSyncing: true);
    final res = await _api.get('/config');
    if (res.success && res.data is Map<String, dynamic>) {
      final d = res.data as Map<String, dynamic>;
      state = state.copyWith(
        schoolName: d['schoolName']?.toString() ?? state.schoolName,
        tagline: d['tagline']?.toString() ?? state.tagline,
        campusCode: d['campusCode']?.toString() ?? state.campusCode,
        address: d['address']?.toString() ?? state.address,
        phone: d['phone']?.toString() ?? state.phone,
        email: d['email']?.toString() ?? state.email,
        primaryColorHex:
            d['primaryColorHex']?.toString() ?? state.primaryColorHex,
        currencyCode: d['currencyCode']?.toString() ?? state.currencyCode,
        timezone: d['timezone']?.toString() ?? state.timezone,
        logoUrl: d['logoUrl']?.toString() ?? state.logoUrl,
        academicSession:
            d['academicSession']?.toString() ?? state.academicSession,
        expenseOwnerThresholdPkr:
            _parseNum(d['expenseOwnerThresholdPkr']) ??
                state.expenseOwnerThresholdPkr,
        defaultLateFinePkr:
            _parseNum(d['defaultLateFinePkr']) ?? state.defaultLateFinePkr,
        challanDueDayOfMonth:
            (d['challanDueDayOfMonth'] as num?)?.toInt() ??
                state.challanDueDayOfMonth,
        language:
            d['defaultLanguage'] == 'UR' ? AppLanguage.ur : AppLanguage.en,
        whatsappEnabled: d['whatsappEnabled'] ?? state.whatsappEnabled,
        emailEnabled: d['emailEnabled'] ?? state.emailEnabled,
        isBackendOnline: true,
        isSyncing: false,
      );
    } else {
      state = state.copyWith(isBackendOnline: false, isSyncing: false);
    }
  }

  void toggleLanguage() {
    final nextLang =
        state.language == AppLanguage.en ? AppLanguage.ur : AppLanguage.en;
    state = state.copyWith(language: nextLang);
  }

  Future<bool> updateSettings({
    String? schoolName,
    String? tagline,
    String? academicSession,
    double? expenseOwnerThresholdPkr,
    double? defaultLateFinePkr,
    int? challanDueDayOfMonth,
    bool? whatsappEnabled,
    bool? emailEnabled,
  }) async {
    state = state.copyWith(
      schoolName: schoolName ?? state.schoolName,
      tagline: tagline ?? state.tagline,
      academicSession: academicSession ?? state.academicSession,
      expenseOwnerThresholdPkr:
          expenseOwnerThresholdPkr ?? state.expenseOwnerThresholdPkr,
      defaultLateFinePkr: defaultLateFinePkr ?? state.defaultLateFinePkr,
      challanDueDayOfMonth: challanDueDayOfMonth ?? state.challanDueDayOfMonth,
      whatsappEnabled: whatsappEnabled ?? state.whatsappEnabled,
      emailEnabled: emailEnabled ?? state.emailEnabled,
    );

    final res = await _api.patch('/config', {
      'schoolName': state.schoolName,
      'tagline': state.tagline,
      'campusCode': state.campusCode,
      'address': state.address,
      'phone': state.phone,
      'email': state.email,
      'academicSession': state.academicSession,
      'expenseOwnerThresholdPkr': state.expenseOwnerThresholdPkr,
      'defaultLateFinePkr': state.defaultLateFinePkr,
      'challanDueDayOfMonth': state.challanDueDayOfMonth,
      'defaultLanguage': state.isUrdu ? 'UR' : 'EN',
      'whatsappEnabled': state.whatsappEnabled,
      'emailEnabled': state.emailEnabled,
    });

    if (res.success) {
      state = state.copyWith(isBackendOnline: true);
    }
    return res.success;
  }
}

final schoolConfigProvider =
    StateNotifierProvider<SchoolConfigNotifier, SchoolConfigState>((ref) {
  final api = ref.watch(apiClientProvider);
  return SchoolConfigNotifier(api);
});
