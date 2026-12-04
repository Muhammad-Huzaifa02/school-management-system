/// Compile-time and environment configuration for the multi-platform Flutter client.
class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000/api/v1',
  );

  static const String defaultTenantSlug = String.fromEnvironment(
    'DEFAULT_TENANT_SLUG',
    defaultValue: 'swiss-science',
  );

  static const String defaultSchoolName = 'Swiss Science School';
  static const String defaultTagline =
      'Autonomous AI-Powered School Management System';
}
