import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../domain/user_model.dart';
import '../domain/user_role.dart';

class AuthState {
  final UserModel? user;
  final bool isLoading;
  final bool isLiveBackend;
  final String? errorMessage;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.isLiveBackend = false,
    this.errorMessage,
  });

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    UserModel? user,
    bool? isLoading,
    bool? isLiveBackend,
    String? errorMessage,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      isLiveBackend: isLiveBackend ?? this.isLiveBackend,
      errorMessage: errorMessage,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiClient _api;

  AuthNotifier(this._api) : super(const AuthState());

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    // 1. Try live NestJS backend first
    final res = await _api.post('/auth/login', {
      'email': email.trim(),
      'password': password,
    });

    if (res.success && res.data is Map<String, dynamic>) {
      final data = res.data as Map<String, dynamic>;
      final token = data['accessToken'] as String?;
      final u = data['user'] as Map<String, dynamic>?;
      if (token != null && u != null) {
        _api.setToken(token);
        final role = UserModel.parseBackendRole(u['role'] as String?);
        state = AuthState(
          user: UserModel(
            id: u['id'] ?? 'usr-live',
            name: u['fullName'] ?? email,
            email: u['email'] ?? email,
            role: role,
            department: role.displayName,
            token: token,
          ),
          isLoading: false,
          isLiveBackend: true,
        );
        return;
      }
    }

    // If backend responded with an explicit auth rejection (401/400), show error
    if (res.statusCode == 401 || res.statusCode == 400) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: res.error ?? 'Invalid email or password credentials.',
      );
      return;
    }

    // 2. Graceful offline/demo fallback when backend server is not running
    await Future.delayed(const Duration(milliseconds: 400));
    final matched = UserModel.demoAccounts.firstWhere(
      (acc) => acc.email.toLowerCase() == email.trim().toLowerCase(),
      orElse: () => UserModel(
        id: 'usr-custom',
        name: 'Staff Member',
        email: email,
        role: UserRole.teacher,
        department: 'General Staff',
      ),
    );

    _api.setToken(null);
    state = AuthState(user: matched, isLoading: false, isLiveBackend: false);
  }

  Future<void> loginAsRole(UserRole role) async {
    final account = UserModel.demoAccounts.firstWhere(
      (a) => a.role == role,
      orElse: () => UserModel.demoAccounts.first,
    );

    // Attempt live token fetch silently using standard seeded password
    final res = await _api.post('/auth/login', {
      'email': account.email,
      'password': r'Admin@123',
    });

    if (res.success && res.data is Map<String, dynamic>) {
      final data = res.data as Map<String, dynamic>;
      final token = data['accessToken'] as String?;
      final u = data['user'] as Map<String, dynamic>?;
      if (token != null && u != null) {
        _api.setToken(token);
        state = AuthState(
          user: account.copyWith(
            id: u['id'] ?? account.id,
            name: u['fullName'] ?? account.name,
            token: token,
          ),
          isLoading: false,
          isLiveBackend: true,
        );
        return;
      }
    }

    _api.setToken(null);
    state = AuthState(user: account, isLoading: false, isLiveBackend: false);
  }

  void logout() {
    _api.setToken(null);
    state = const AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final api = ref.watch(apiClientProvider);
  return AuthNotifier(api);
});

/// Theme Mode Provider (SRS-UI-008: Light and Dark theme support)
class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.light);

  void toggleTheme() {
    state = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
  }

  void setTheme(ThemeMode mode) {
    state = mode;
  }
}

final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
});
