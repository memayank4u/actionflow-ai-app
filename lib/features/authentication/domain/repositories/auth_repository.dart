import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<AuthSessionEntity> register({
    required String name,
    required String email,
    required String password,
    required String timezone,
  });

  Future<AuthSessionEntity> login({
    required String email,
    required String password,
  });

  Future<UserEntity> getMe();

  Future<UserEntity> updateProfile({String? name, String? timezone});

  Future<void> logout();

  bool hasStoredSession();
}
