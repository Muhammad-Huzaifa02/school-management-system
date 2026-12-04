import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:school_management_system/core/network/api_client.dart';
import 'package:school_management_system/core/settings/app_settings_provider.dart';

void main() {
  group('SchoolConfigNotifier', () {
    test('defaults to Swiss Science School SaaS tenant', () {
      final api = ApiClient(
        httpClient: MockClient((_) async => http.Response('{}', 404)),
      );
      final notifier = SchoolConfigNotifier(api, autoSync: false);

      expect(notifier.state.tenantSlug, equals('swiss-science'));
      expect(notifier.state.schoolName, equals('Swiss Science School'));
      expect(notifier.state.expenseOwnerThresholdPkr, equals(50000));
    });

    test('switches tenant and hydrates branding from /tenants/resolve/:slug and /config',
        () async {
      final mockClient = MockClient((req) async {
        if (req.url.path.endsWith('/tenants/resolve/gcms-lahore')) {
          return http.Response(
            jsonEncode({
              'slug': 'gcms-lahore',
              'schoolName': 'Govt. Central Model School, Lahore',
              'campusCode': 'GCMS-LHR-01',
              'tagline': 'Public Flagship Campus',
              'primaryColorHex': '#1E3A8A',
              'currencyCode': 'PKR',
              'timezone': 'Asia/Karachi',
              'defaultLanguage': 'EN',
            }),
            200,
          );
        }
        if (req.url.path.endsWith('/config')) {
          return http.Response(
            jsonEncode({
              'schoolName': 'Govt. Central Model School, Lahore',
              'expenseOwnerThresholdPkr': '75000.00',
              'defaultLateFinePkr': '400.00',
              'defaultLanguage': 'UR',
            }),
            200,
          );
        }
        return http.Response('{}', 404);
      });

      final api = ApiClient(httpClient: mockClient);
      final notifier = SchoolConfigNotifier(api, autoSync: false);

      final switched = await notifier.switchTenant('gcms-lahore');
      expect(switched, isTrue);
      expect(api.tenantSlug, equals('gcms-lahore'));
      expect(
        notifier.state.schoolName,
        equals('Govt. Central Model School, Lahore'),
      );
      expect(notifier.state.expenseOwnerThresholdPkr, equals(75000));
      expect(notifier.state.defaultLateFinePkr, equals(400));
      expect(notifier.state.isUrdu, isTrue);
      expect(notifier.state.isBackendOnline, isTrue);
    });
  });
}
