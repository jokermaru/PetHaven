import 'dart:io';

import '../entities/user.dart';
import '../../core/utils/result.dart';

abstract interface class AuthRepository {
  Future<Result<({User user, String token})>> login({
    required String email,
    required String password,
    String deviceName = 'mobile',
  });

  Future<Result<({User user, String token})>> register({
    required String name,
    required String username,
    required List<String> personas,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? dateOfBirth,
    String deviceName = 'mobile',
  });

  Future<Result<void>> logout();

  Future<Result<User>> me();

  Future<Result<User>> updateProfile({
    required int id,
    required String name,
    required String username,
    required List<String> personas,
    required String email,
    String? dateOfBirth,
  });

  Future<Result<User>> uploadAvatar({
    required File file,
    void Function(int sent, int total)? onSendProgress,
  });

  Future<Result<User>> removeAvatar();

  Future<Result<void>> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  });
}
