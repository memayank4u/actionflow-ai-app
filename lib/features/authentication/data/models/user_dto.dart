import '../../domain/entities/user_entity.dart';

class UserDto {
  const UserDto({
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

  factory UserDto.fromJson(Map<String, dynamic> json) {
    return UserDto(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      timezone: json['timezone'] as String,
      preferredAiProvider: (json['preferred_ai_provider'] as String?) ?? 'mock',
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  UserEntity toEntity() {
    return UserEntity(
      id: id,
      name: name,
      email: email,
      timezone: timezone,
      preferredAiProvider: preferredAiProvider,
      createdAt: createdAt,
    );
  }
}
