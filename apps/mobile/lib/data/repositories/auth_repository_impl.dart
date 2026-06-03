import 'package:dio/dio.dart';
import '../../core/network/api_error_mapper.dart';
import '../../core/utils/result.dart';
import '../../data/datasources/local/token_storage_service.dart';
import '../../data/datasources/remote/auth_api_service.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthApiService authApiService,
    required TokenStorageService tokenStorage,
  }) : this._(authApiService, tokenStorage);

  const AuthRepositoryImpl._(this._authApiService, this._tokenStorage);

  final AuthApiService _authApiService;
  final TokenStorageService _tokenStorage;

  @override
  Future<Result<({User user, String token})>> login({
    required String email,
    required String password,
    String deviceName = 'mobile',
  }) async {
    try {
      final result = await _authApiService.login(
        email: email,
        password: password,
        deviceName: deviceName,
      );
      await _tokenStorage.saveToken(result.token);
      return Success((user: result.user, token: result.token));
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<({User user, String token})>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    String deviceName = 'mobile',
  }) async {
    try {
      final result = await _authApiService.register(
        name: name,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
        deviceName: deviceName,
      );
      await _tokenStorage.saveToken(result.token);
      return Success((user: result.user, token: result.token));
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await _authApiService.logout();
      await _tokenStorage.clearToken();
      return const Success(null);
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<User>> me() async {
    try {
      return Success(await _authApiService.me());
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<User>> updateProfile({
    required int id,
    required String name,
    required String email,
    String? password,
  }) async {
    try {
      return Success(
        await _authApiService.updateProfile(
          id: id,
          name: name,
          email: email,
          password: password,
        ),
      );
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }
}
