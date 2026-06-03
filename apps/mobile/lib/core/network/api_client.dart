import 'package:dio/dio.dart';
import '../../data/datasources/local/token_storage_service.dart';
import '../constants/api_constants.dart';

class ApiClient {
  ApiClient({Dio? dio, TokenStorageService? tokenStorage})
    : _dio = dio ?? _buildDio(),
      _tokenStorage = tokenStorage ?? const TokenStorageService();

  final Dio _dio;
  final TokenStorageService _tokenStorage;

  static Dio _buildDio() {
    return Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );
  }

  Future<Options> _authOptions() async {
    final token = await _tokenStorage.readToken();
    return Options(
      headers: token != null ? {'Authorization': 'Bearer $token'} : {},
    );
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool auth = true,
  }) async {
    return _dio.get<T>(
      path,
      queryParameters: queryParameters,
      options: auth ? await _authOptions() : null,
    );
  }

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    bool auth = true,
  }) async {
    return _dio.post<T>(
      path,
      data: data,
      options: auth ? await _authOptions() : null,
    );
  }

  Future<Response<T>> patch<T>(
    String path, {
    Object? data,
    bool auth = true,
  }) async {
    return _dio.patch<T>(
      path,
      data: data,
      options: auth ? await _authOptions() : null,
    );
  }

  Future<Response<T>> delete<T>(String path, {bool auth = true}) async {
    return _dio.delete<T>(path, options: auth ? await _authOptions() : null);
  }
}
