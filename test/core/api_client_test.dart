import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:school_management_system/core/network/api_client.dart';

void main() {
  group('ApiClient SaaS & Observability Headers', () {
    test('injects X-Tenant-Slug, X-Correlation-Id, and Authorization headers',
        () async {
      late http.Request captured;
      final client = MockClient((req) async {
        captured = req;
        return http.Response(jsonEncode({'ok': true}), 200);
      });

      final api = ApiClient(
        baseUrl: 'http://localhost:3000/api/v1',
        tenantSlug: 'swiss-science',
        httpClient: client,
      );
      api.setToken('jwt-token-123');
      api.setTenantSlug('gcms-lahore');

      final res = await api.get('/students');
      expect(res.success, isTrue);
      expect(captured.headers['X-Tenant-Slug'], equals('gcms-lahore'));
      expect(captured.headers['X-Correlation-Id'], isNotEmpty);
      expect(captured.headers['Authorization'], equals('Bearer jwt-token-123'));
    });

    test('parses standardized backend errorCode and correlationId', () async {
      final client = MockClient((req) async {
        return http.Response(
          jsonEncode({
            'statusCode': 400,
            'errorCode': 'INVALID_TENANT_SLUG',
            'message': 'Tenant slug is invalid',
            'correlationId': 'corr-abc',
          }),
          400,
        );
      });

      final api = ApiClient(httpClient: client);
      final res = await api.post('/tenants', {'slug': 'bad'});

      expect(res.success, isFalse);
      expect(res.statusCode, equals(400));
      expect(res.errorCode, equals('INVALID_TENANT_SLUG'));
      expect(res.error, equals('Tenant slug is invalid'));
      expect(res.correlationId, equals('corr-abc'));
    });

    test('supports put, delete, and /health liveness check', () async {
      final methods = <String>[];
      final client = MockClient((req) async {
        methods.add('${req.method} ${req.url.path}');
        return http.Response(jsonEncode({'status': 'ok'}), 200);
      });

      final api = ApiClient(httpClient: client);
      expect(await api.checkHealth(), isTrue);
      expect((await api.put('/items/1', {'name': 'Updated'})).success, isTrue);
      expect((await api.delete('/items/1')).success, isTrue);
      expect(
        methods,
        containsAll([
          'GET /api/v1/health',
          'PUT /api/v1/items/1',
          'DELETE /api/v1/items/1',
        ]),
      );
    });
  });
}
