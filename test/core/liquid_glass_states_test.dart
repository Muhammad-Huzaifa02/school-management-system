import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_management_system/core/theme/app_theme.dart';
import 'package:school_management_system/core/theme/liquid_glass.dart';

void main() {
  group('Liquid Glass State Widgets', () {
    testWidgets('renders loading, empty, and error states with retry callback',
        (WidgetTester tester) async {
      var retried = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          home: Scaffold(
            body: Column(
              children: [
                const LiquidGlassLoadingState(message: 'Loading tenant...'),
                const LiquidGlassEmptyState(
                  title: 'No Records Found',
                  subtitle: 'Create a new student admission to begin.',
                ),
                LiquidGlassErrorState(
                  title: 'Network Error',
                  message: 'Backend unreachable',
                  onRetry: () => retried = true,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Loading tenant...'), findsOneWidget);
      expect(find.text('No Records Found'), findsOneWidget);
      expect(find.text('Network Error'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pump();
      expect(retried, isTrue);
    });

    testWidgets('LiquidGlassLoadingState respects reduced motion',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Scaffold(
              body: LiquidGlassLoadingState(message: 'Reduced motion loading'),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.hourglass_top_rounded), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });
}
