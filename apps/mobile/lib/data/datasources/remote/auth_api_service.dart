import 'dart:io';

import 'package:dio/dio.dart';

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
    required String username,
    required List<String> personas,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? dateOfBirth,
    String deviceName = 'mobile',
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/auth/register',
      data: {
        'name': name,
        'username': username,
        'personas': personas,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'device_name': deviceName,
        'date_of_birth': ?dateOfBirth,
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
    required String username,
    required List<String> personas,
    required String email,
    String? dateOfBirth,
  }) async {
    final response = await _client.patch<Map<String, dynamic>>(
      '/users/$id',
      data: {
        'name': name.trim(),
        'username': username.trim(),
        'personas': personas,
        'email': email.trim(),
        'date_of_birth': ?dateOfBirth,
      },
    );
    return UserModel.fromJson(response.data!['data'] as Map<String, dynamic>);
  }

  Future<UserModel> uploadAvatar({
    required File file,
    void Function(int sent, int total)? onSendProgress,
  }) async {
    final formData = FormData.fromMap({
      'avatar': await MultipartFile.fromFile(
        file.path,
        filename: 'avatar.webp',
        contentType: DioMediaType('image', 'webp'),
      ),
    });

    final response = await _client.postMultipart<Map<String, dynamic>>(
      '/users/avatar',
      data: formData,
      onSendProgress: onSendProgress,
    );

    return UserModel.fromJson(response.data!['data'] as Map<String, dynamic>);
  }

  Future<UserModel> deleteAvatar() async {
    final response = await _client.delete<Map<String, dynamic>>(
      '/users/avatar',
    );
    return UserModel.fromJson(response.data!['data'] as Map<String, dynamic>);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    await _client.post<void>(
      '/auth/change-password',
      data: {
        'current_password': currentPassword,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );
  }

  AuthApiResponse _parseAuthResponse(Map<String, dynamic>? payload) {
    final data = payload!['data'] as Map<String, dynamic>;

    return (
      user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
      token: data['token'] as String,
    );
  }
}
