import '../../../core/network/api_client.dart';
import '../../models/user_model.dart';

typedef AuthApiResponse = ({UserModel user, String token});

class AuthApiService {
  const AuthApiService(this._client);

  final ApiClient _client;

  Future<AuthApiResponse> login({
    required String email,
    required String password,
    String deviceName = 'mobile',
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'email': email, 'password': password, 'device_name': deviceName},
      auth: false,
    );

    return _parseAuthResponse(response.data);
  }

  Future<AuthApiResponse> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    String deviceName = 'mobile',
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/auth/register',
      data: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'device_name': deviceName,
      },
      auth: false,
    );

    return _parseAuthResponse(response.data);
  }

  Future<void> logout() => _client.post<void>('/auth/logout');

  Future<UserModel> me() async {
    final response = await _client.get<Map<String, dynamic>>('/auth/me');
    return UserModel.fromJson(response.data!['data'] as Map<String, dynamic>);
  }

  Future<UserModel> updateProfile({
    required int id,
    required String name,
    required String email,
    String? password,
  }) async {
    final response = await _client.patch<Map<String, dynamic>>(
      '/users/$id',
      data: {
        'name': name.trim(),
        'email': email.trim(),
        if (password != null && password.isNotEmpty) 'password': password,
      },
    );
    return UserModel.fromJson(response.data!['data'] as Map<String, dynamic>);
  }

  AuthApiResponse _parseAuthResponse(Map<String, dynamic>? payload) {
    final data = payload!['data'] as Map<String, dynamic>;

    return (
      user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
      token: data['token'] as String,
    );
  }
}
