// lib/features/auth/data/datasources/auth_remote_datasource.dart

import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../models/user_model.dart';

// ─── Abstract contract ────────────────────────────────────────────────────────

abstract class AuthRemoteDataSource {
  /// POST /login → returns token + user data
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  });

  /// POST /register → creates account, returns token + user data
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  });

  /// POST /logout → invalidates token on server
  Future<void> logout({required String token});

  /// GET /user → returns authenticated user profile
  Future<UserModel> fetchProfile({required String token});
}

// ─── Implementation ───────────────────────────────────────────────────────────

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio;

  const AuthRemoteDataSourceImpl(this.dio);

  @override
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await dio.post(
        '/login',
        data: {'email': email, 'password': password},
      );

      if (response.statusCode == 200 && response.data is Map) {
        final data = Map<String, dynamic>.from(response.data as Map);
        if (!data.containsKey('token')) {
          throw const ServerException('Login response missing token');
        }
        return data;
      }

      final msg = _extractMessage(response.data) ?? 'Login failed';
      throw ServerException(msg);
    } on DioException catch (e) {
      throw ServerException(_handleDioError(e));
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException('Unexpected error during login');
    }
  }

  @override
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      // Step 1: register
      final registerResponse = await dio.post(
        '/register',
        data: {
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': password,
        },
      );

      if (registerResponse.statusCode != 201) {
        final msg = _extractMessage(registerResponse.data) ?? 'Registration failed';
        throw ServerException(msg);
      }

      // Step 2: auto-login — same pattern as login()
      final loginData = await login(email: email, password: password);
      return loginData;
    } on DioException catch (e) {
      throw ServerException(_handleDioError(e));
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException('Unexpected error during registration');
    }
  }

  @override
  Future<void> logout({required String token}) async {
    try {
      await dio.post(
        '/logout',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      // We don't throw on non-200 here — token deletion must happen regardless.
    } on DioException {
      // Best effort: server-side logout failure doesn't block local wipe.
    }
  }

  @override
  Future<UserModel> fetchProfile({required String token}) async {
    try {
      final response = await dio.get(
        '/user',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200 && response.data is Map) {
        return UserModel.fromJson(Map<String, dynamic>.from(response.data as Map));
      }

      throw const ServerException('Failed to load profile');
    } on DioException catch (e) {
      throw ServerException(_handleDioError(e));
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException('Unexpected error loading profile');
    }
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────

  String? _extractMessage(dynamic data) {
    if (data is Map && data.containsKey('message')) {
      return data['message']?.toString();
    }
    return null;
  }

  String _handleDioError(DioException e) {
    if (e.response?.data is Map) {
      return _extractMessage(e.response!.data) ?? 'Server error occurred';
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timed out. Check your network.';
      case DioExceptionType.connectionError:
        return 'No internet connection.';
      default:
        return 'Network request failed';
    }
  }
}