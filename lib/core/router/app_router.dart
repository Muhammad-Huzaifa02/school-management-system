import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/auth_provider.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/students/presentation/students_screen.dart';
import '../../features/academics/presentation/academics_screen.dart';
import '../../features/examinations/presentation/examinations_screen.dart';
import '../../features/finance/presentation/finance_screen.dart';
import '../../features/staff/presentation/staff_screen.dart';
import '../../features/library/presentation/library_screen.dart';
import '../../features/transport/presentation/transport_screen.dart';
import '../../features/ai_assistant/presentation/ai_assistant_screen.dart';
import '../../features/audit/presentation/audit_screen.dart';
import '../responsive/portal_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/dashboard',
    redirect: (context, state) {
      final isAuth = authState.isAuthenticated;
      final isLoggingIn = state.matchedLocation == '/login';

      if (!isAuth && !isLoggingIn) {
        return '/login';
      }
      if (isAuth && isLoggingIn) {
        return '/dashboard';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          final location = state.matchedLocation;
          int selectedIndex = 0;
          if (location.startsWith('/students')) {
            selectedIndex = 1;
          } else if (location.startsWith('/academics')) {
            selectedIndex = 2;
          } else if (location.startsWith('/examinations')) {
            selectedIndex = 3;
          } else if (location.startsWith('/finance')) {
            selectedIndex = 4;
          } else if (location.startsWith('/staff')) {
            selectedIndex = 5;
          } else if (location.startsWith('/library')) {
            selectedIndex = 6;
          } else if (location.startsWith('/transport')) {
            selectedIndex = 7;
          } else if (location.startsWith('/ai-assistant')) {
            selectedIndex = 8;
          } else if (location.startsWith('/audit')) {
            selectedIndex = 9;
          }

          return PortalShell(
            selectedIndex: selectedIndex,
            onDestinationSelected: (index) {
              switch (index) {
                case 0:
                  context.go('/dashboard');
                  break;
                case 1:
                  context.go('/students');
                  break;
                case 2:
                  context.go('/academics');
                  break;
                case 3:
                  context.go('/examinations');
                  break;
                case 4:
                  context.go('/finance');
                  break;
                case 5:
                  context.go('/staff');
                  break;
                case 6:
                  context.go('/library');
                  break;
                case 7:
                  context.go('/transport');
                  break;
                case 8:
                  context.go('/ai-assistant');
                  break;
                case 9:
                  context.go('/audit');
                  break;
              }
            },
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/students',
            builder: (context, state) => const StudentsScreen(),
          ),
          GoRoute(
            path: '/academics',
            builder: (context, state) => const AcademicsScreen(),
          ),
          GoRoute(
            path: '/examinations',
            builder: (context, state) => const ExaminationsScreen(),
          ),
          GoRoute(
            path: '/finance',
            builder: (context, state) => const FinanceScreen(),
          ),
          GoRoute(
            path: '/staff',
            builder: (context, state) => const StaffScreen(),
          ),
          GoRoute(
            path: '/library',
            builder: (context, state) => const LibraryScreen(),
          ),
          GoRoute(
            path: '/transport',
            builder: (context, state) => const TransportScreen(),
          ),
          GoRoute(
            path: '/ai-assistant',
            builder: (context, state) => const AIAssistantScreen(),
          ),
          GoRoute(
            path: '/audit',
            builder: (context, state) => const AuditScreen(),
          ),
        ],
      ),
    ],
  );
});
