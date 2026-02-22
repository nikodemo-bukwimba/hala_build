// lib/features/auth/data/datasources/auth_local_datasource.dart

import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/error/exceptions.dart';

abstract class AuthLocalDataSource {
  Future<void> saveToken(String token);
  Future<String?> readToken();
  Future<void> deleteToken();

  /// Saves the user data map returned from login/register
  /// so profile can read it offline without a separate API call.
  Future<void> saveUserData(Map<String, dynamic> userData);
  Future<Map<String, dynamic>?> readUserData();
  Future<void> clearUserData();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final FlutterSecureStorage storage;

  static const _tokenKey = 'auth_token';
  static const _userDataKey = 'auth_user_data';

  const AuthLocalDataSourceImpl(this.storage);

  @override
  Future<void> saveToken(String token) async {
    try {
      await storage.write(key: _tokenKey, value: token);
    } catch (e) {
      throw CacheException('Failed to save token: $e');
    }
  }

  @override
  Future<String?> readToken() async {
    try {
      return await storage.read(key: _tokenKey);
    } catch (e) {
      throw CacheException('Failed to read token: $e');
    }
  }

  @override
  Future<void> deleteToken() async {
    try {
      await storage.delete(key: _tokenKey);
    } catch (e) {
      throw CacheException('Failed to delete token: $e');
    }
  }

  @override
  Future<void> saveUserData(Map<String, dynamic> userData) async {
    try {
      await storage.write(key: _userDataKey, value: jsonEncode(userData));
    } catch (e) {
      throw CacheException('Failed to save user data: $e');
    }
  }

  @override
  Future<Map<String, dynamic>?> readUserData() async {
    try {
      final json = await storage.read(key: _userDataKey);
      if (json == null) return null;
      return Map<String, dynamic>.from(jsonDecode(json) as Map);
    } catch (e) {
      return null; // corrupt cache — treat as empty
    }
  }

  @override
  Future<void> clearUserData() async {
    try {
      await storage.delete(key: _userDataKey);
    } catch (e) {
      throw CacheException('Failed to clear user data: $e');
    }
  }
}
