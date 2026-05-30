import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../features/auth/models/user_model.dart';

/// Thin wrapper around [FlutterSecureStorage] for persisting auth tokens and
/// user data.
///
/// All keys are namespaced with a `radio_gym_` prefix to avoid collisions if
/// the device keychain is shared.
class StorageService {
  StorageService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _storage;

  // ── Key constants ──────────────────────────────────────────────────────

  static const String _tokenKey = 'radio_gym_jwt_token';
  static const String _refreshTokenKey = 'radio_gym_refresh_token';
  static const String _userKey = 'radio_gym_user';

  // ── JWT Token ─────────────────────────────────────────────────────────

  Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<String?> getToken() async {
    return _storage.read(key: _tokenKey);
  }

  Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
  }

  // ── Refresh Token ─────────────────────────────────────────────────────

  Future<void> saveRefreshToken(String token) async {
    await _storage.write(key: _refreshTokenKey, value: token);
  }

  Future<String?> getRefreshToken() async {
    return _storage.read(key: _refreshTokenKey);
  }

  Future<void> deleteRefreshToken() async {
    await _storage.delete(key: _refreshTokenKey);
  }

  // ── User data ─────────────────────────────────────────────────────────

  /// Persists [user] as a JSON string.
  Future<void> saveUser(UserModel user) async {
    final jsonString = jsonEncode(user.toJson());
    await _storage.write(key: _userKey, value: jsonString);
  }

  /// Returns the stored [UserModel], or `null` if none exists.
  Future<UserModel?> getUser() async {
    final jsonString = await _storage.read(key: _userKey);
    if (jsonString == null || jsonString.isEmpty) return null;

    try {
      final map = jsonDecode(jsonString) as Map<String, dynamic>;
      return UserModel.fromJson(map);
    } catch (_) {
      // Corrupted data — remove it.
      await _storage.delete(key: _userKey);
      return null;
    }
  }

  Future<void> deleteUser() async {
    await _storage.delete(key: _userKey);
  }

  // ── Bulk operations ───────────────────────────────────────────────────

  /// Persists both tokens and user data in one call (used after login /
  /// registration).
  Future<void> saveAuthData({
    required String token,
    String? refreshToken,
    UserModel? user,
  }) async {
    await saveToken(token);
    if (refreshToken != null) {
      await saveRefreshToken(refreshToken);
    }
    if (user != null) {
      await saveUser(user);
    }
  }

  /// Wipes all auth-related keys (used on logout).
  Future<void> clearAll() async {
    await Future.wait([
      deleteToken(),
      deleteRefreshToken(),
      deleteUser(),
    ]);
  }

  /// Returns `true` if a JWT token is stored (does **not** validate it).
  Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}
