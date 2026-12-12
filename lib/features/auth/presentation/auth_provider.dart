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

  AuthNotifier(this._api) : super(const AuthState()) {
    _checkExistingBackendSession();
  }

  Future<void> _checkExistingBackendSession() async {
    final token = _api.accessToken;
    if (token != null && token.isNotEmpty) {
      final res = await _api.get('/auth/me');
      if (res.success && res.data is Map<String, dynamic>) {
        final u = res.data as Map<String, dynamic>;
        final role = UserModel.parseBackendRole(u['role'] as String?);
        state = AuthState(
          user: UserModel(
            id: u['id'] ?? 'usr-live',
            name: u['fullName'] ?? u['email'] ?? 'Authenticated User',
            email: u['email'] ?? '',
            role: role,
            department: u['department'] ?? role.displayName,
            campus: u['campus'] ?? 'Swiss Science School',
            token: token,
          ),
          isLoading: false,
          isLiveBackend: true,
        );
      }
    }
  }

  Future<void> login(String identifier, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    // 1. Send authentication request to live NestJS backend API
    final res = await _api.post('/auth/login', {
      'identifier': identifier.trim(),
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
            name: u['fullName'] ?? identifier,
            email: u['email'] ?? identifier,
            role: role,
            department: u['department'] ?? role.displayName,
            campus: u['campus'] ?? 'Swiss Science School',
            token: token,
          ),
          isLoading: false,
          isLiveBackend: true,
        );
        return;
      }
    }

    // If backend responded with an explicit auth rejection (401/400), display backend error
    if (res.statusCode == 401 || res.statusCode == 400) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: res.error ?? 'Invalid credentials. Please verify identifier and password.',
      );
      return;
    }

    // 2. Offline fallback if local server is unreachable
    await Future.delayed(const Duration(milliseconds: 300));
    final matchedRole = _guessRoleFromIdentifier(identifier);

    _api.setToken(null);
    state = AuthState(
      user: UserModel(
        id: 'usr-${DateTime.now().millisecondsSinceEpoch}',
        name: identifier.contains('@')
            ? identifier.split('@').first.toUpperCase()
            : identifier.toUpperCase(),
        email: identifier.contains('@') ? identifier : '$identifier@sss.edu.pk',
        role: matchedRole,
        department: matchedRole.displayName,
      ),
      isLoading: false,
      isLiveBackend: false,
    );
  }

  UserRole _guessRoleFromIdentifier(String id) {
    final lower = id.toLowerCase();
    if (lower.contains('owner')) return UserRole.owner;
    if (lower.contains('principal') && !lower.contains('vp')) return UserRole.principal;
    if (lower.contains('vp') || lower.contains('vice')) return UserRole.vicePrincipal;
    if (lower.contains('account') || lower.contains('fee')) return UserRole.accountant;
    if (lower.contains('admis')) return UserRole.admissionsOfficer;
    if (lower.contains('exam')) return UserRole.examinationController;
    if (lower.contains('lib')) return UserRole.librarian;
    if (lower.contains('trans')) return UserRole.transportManager;
    return UserRole.teacher;
  }

  void logout() {
    _api.post('/auth/logout', {});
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
