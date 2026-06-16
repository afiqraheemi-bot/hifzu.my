import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/core/storage/token_storage.dart';
import 'package:hifzu_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:hifzu_mobile/features/auth/domain/entities/auth_session.dart';

class AuthState {
  const AuthState({this.user});

  final AuthUser? user;
  bool get isAuthenticated => user != null;
}

class AuthController extends AsyncNotifier<AuthState> {
  @override
  Future<AuthState> build() async {
    final storage = ref.read(tokenStorageProvider);
    if (await storage.readAccessToken() == null) return const AuthState();

    try {
      return AuthState(user: await ref.read(authRepositoryProvider).me());
    } catch (_) {
      await storage.clearAccessToken();
      return const AuthState();
    }
  }

  Future<void> login({required String email, required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final session = await ref
          .read(authRepositoryProvider)
          .login(email: email, password: password);
      await ref.read(tokenStorageProvider).writeAccessToken(session.token);
      return AuthState(user: session.user);
    });
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final session = await ref
          .read(authRepositoryProvider)
          .register(name: name, email: email, password: password);
      await ref.read(tokenStorageProvider).writeAccessToken(session.token);
      return AuthState(user: session.user);
    });
  }

  Future<void> logout() async {
    try {
      await ref.read(authRepositoryProvider).logout();
    } finally {
      final storage = ref.read(tokenStorageProvider);
      await storage.clearAccessToken();
      // Clear persisted child selection so the next login starts fresh.
      await storage.clearSelectedChildId().catchError((_) {});
      state = const AsyncData(AuthState());
    }
  }
}

final authControllerProvider = AsyncNotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
