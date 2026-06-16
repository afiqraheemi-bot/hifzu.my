import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/core/network/dio_provider.dart';
import 'package:hifzu_mobile/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:hifzu_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:hifzu_mobile/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote);

  final AuthRemoteDataSource _remote;

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) => _remote.login(email: email, password: password);

  @override
  Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
  }) => _remote.register(name: name, email: email, password: password);

  @override
  Future<void> logout() => _remote.logout();

  @override
  Future<AuthUser> me() => _remote.me();
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(AuthRemoteDataSource(ref.watch(dioProvider)));
});
