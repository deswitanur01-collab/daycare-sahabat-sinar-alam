import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/api_exception.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';

enum AuthStatus { initial, unauthenticated, authenticated }

class AuthSessionState {
  const AuthSessionState({
    this.status = AuthStatus.initial,
    this.user,
    this.isLoading = false,
    this.errorMessage,
  });

  final AuthStatus status;
  final UserModel? user;
  final bool isLoading;
  final String? errorMessage;

  String? get role => user?.role;
  String? get userName => user?.name;
  String? get userEmail => user?.email;

  bool get isAuthenticated => status == AuthStatus.authenticated && user != null;
  bool get isParent => role == AppConstants.roleParent;
  bool get isHeadCaregiver => role == AppConstants.roleHeadCaregiver;

  AuthSessionState copyWith({
    AuthStatus? status,
    UserModel? user,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    bool clearUser = false,
  }) {
    return AuthSessionState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AuthSessionNotifier extends Notifier<AuthSessionState> {
  @override
  AuthSessionState build() {
    return const AuthSessionState(status: AuthStatus.unauthenticated);
  }

  Future<void> restoreSession() async {
    final storage = ref.read(secureStorageServiceProvider);
    final token = await storage.getToken();
    if (token == null || token.isEmpty) {
      state = const AuthSessionState(status: AuthStatus.unauthenticated);
      return;
    }

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await ref.read(authRepositoryProvider).me();
      await storage.saveRole(user.role);
      state = AuthSessionState(
        status: AuthStatus.authenticated,
        user: user,
      );
    } catch (_) {
      await storage.clearAll();
      state = const AuthSessionState(status: AuthStatus.unauthenticated);
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await ref.read(authRepositoryProvider).login(
            email: email,
            password: password,
          );
      final storage = ref.read(secureStorageServiceProvider);
      await storage.saveToken(result.token);
      await storage.saveRole(result.user.role);

      state = AuthSessionState(
        status: AuthStatus.authenticated,
        user: result.user,
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message,
      );
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
    String? address,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await ref.read(authRepositoryProvider).register(
            name: name,
            email: email,
            phone: phone,
            password: password,
            passwordConfirmation: passwordConfirmation,
            address: address,
          );
      final storage = ref.read(secureStorageServiceProvider);
      await storage.saveToken(result.token);
      await storage.saveRole(result.user.role);

      state = AuthSessionState(
        status: AuthStatus.authenticated,
        user: result.user,
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message,
      );
      return false;
    }
  }

  Future<bool> updateProfile(Map<String, dynamic> payload) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final updated =
          await ref.read(authRepositoryProvider).updateProfile(payload);
      state = state.copyWith(
        user: updated,
        isLoading: false,
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message,
      );
      return false;
    }
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    await ref.read(secureStorageServiceProvider).clearAll();
    state = const AuthSessionState(status: AuthStatus.unauthenticated);
  }

  /// Helper for tests or local preview
  void setAuthenticated({
    required String role,
    required String userName,
    required String userEmail,
  }) {
    state = AuthSessionState(
      status: AuthStatus.authenticated,
      user: UserModel(
        id: 1,
        name: userName,
        email: userEmail,
        phone: '081234567890',
        role: role,
        isActive: true,
      ),
    );
  }

  void setUnauthenticated() {
    state = const AuthSessionState(status: AuthStatus.unauthenticated);
  }
}

final authSessionProvider =
    NotifierProvider<AuthSessionNotifier, AuthSessionState>(
  AuthSessionNotifier.new,
);
