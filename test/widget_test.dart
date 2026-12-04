import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:school_management_system/core/network/api_client.dart';
import 'package:school_management_system/main.dart';

void main() {
  testWidgets('App initializes with dynamic Swiss Science School SaaS branding',
      (WidgetTester tester) async {
    final mockClient = MockClient((request) async {
      if (request.url.path.endsWith('/config')) {
        return http.Response(
          jsonEncode({
            'schoolName': 'Swiss Science School',
            'tagline': 'Autonomous AI-Powered School Management System',
            'campusCode': 'SSS-MAIN-01',
            'defaultLanguage': 'EN',
          }),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiClientProvider.overrideWithValue(ApiClient(httpClient: mockClient)),
        ],
        child: const SchoolManagementApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Swiss Science School'), findsWidgets);
    expect(find.text('Sign In to Portal'), findsOneWidget);
  });
}
