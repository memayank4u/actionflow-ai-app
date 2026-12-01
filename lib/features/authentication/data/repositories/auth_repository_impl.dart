import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user_dto.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required ApiClient apiClient,
    required TokenStorage tokenStorage,
  }) : _apiClient = apiClient,
       _tokenStorage = tokenStorage;

  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  @override
  bool hasStoredSession() {
    final token = _tokenStorage.readToken();
    return token != null && token.isNotEmpty;
  }

  @override
  Future<AuthSessionEntity> register({
    required String name,
    required String email,
    required String password,
    required String timezone,
  }) async {
    final data =
        await _apiClient.post(
              ApiEndpoints.register,
              data: {
                'name': name,
                'email': email,
                'password': password,
                'timezone': timezone,
              },
            )
            as Map<String, dynamic>;

    final token = data['access_token'] as String;
    await _tokenStorage.saveToken(token);
    final user = UserDto.fromJson(
      data['user'] as Map<String, dynamic>,
    ).toEntity();
    return AuthSessionEntity(accessToken: token, user: user);
  }

  @override
  Future<AuthSessionEntity> login({
    required String email,
    required String password,
  }) async {
    final data =
        await _apiClient.post(
              ApiEndpoints.login,
              data: {'email': email, 'password': password},
            )
            as Map<String, dynamic>;

    final token = data['access_token'] as String;
    await _tokenStorage.saveToken(token);
    final user = UserDto.fromJson(
      data['user'] as Map<String, dynamic>,
    ).toEntity();
    return AuthSessionEntity(accessToken: token, user: user);
  }

  @override
  Future<UserEntity> getMe() async {
    final data = await _apiClient.get(ApiEndpoints.me) as Map<String, dynamic>;
    return UserDto.fromJson(data).toEntity();
  }

  @override
  Future<UserEntity> updateProfile({String? name, String? timezone}) async {
    final payload = <String, dynamic>{};
    if (name != null) payload['name'] = name;
    if (timezone != null) payload['timezone'] = timezone;
    final data =
        await _apiClient.patch(ApiEndpoints.me, data: payload)
            as Map<String, dynamic>;
    return UserDto.fromJson(data).toEntity();
  }

  @override
  Future<void> logout() => _tokenStorage.clearToken();
}
