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
    required String email,
    required String password,
    required String passwordConfirmation,
    String deviceName = 'mobile',
  });

  Future<Result<void>> logout();

  Future<Result<User>> me();

  Future<Result<User>> updateProfile({
    required int id,
    required String name,
    required String email,
    String? password,
  });
}
