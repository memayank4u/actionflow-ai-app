class UserEntity {
  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.timezone,
    required this.preferredAiProvider,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final String timezone;
  final String preferredAiProvider;
  final DateTime createdAt;
}

class AuthSessionEntity {
  const AuthSessionEntity({required this.accessToken, required this.user});

  final String accessToken;
  final UserEntity user;
}
