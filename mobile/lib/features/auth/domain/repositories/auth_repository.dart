import 'package:hifzu_mobile/features/auth/domain/entities/auth_session.dart';

abstract interface class AuthRepository {
  Future<AuthSession> login({required String email, required String password});
  Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
  });
  Future<AuthUser> me();
  Future<void> logout();
}
