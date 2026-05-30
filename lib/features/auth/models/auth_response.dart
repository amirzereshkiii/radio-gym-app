import 'user_model.dart';

/// Wrapper returned by login / register endpoints.
class AuthResponse {
  const AuthResponse({
    required this.success,
    this.token,
    this.refreshToken,
    this.user,
    this.message,
  });

  final bool success;
  final String? token;
  final String? refreshToken;
  final UserModel? user;
  final String? message;

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;

    return AuthResponse(
      success: json['success'] as bool? ?? true,
      token: data['token'] as String? ?? data['access_token'] as String?,
      refreshToken:
          data['refresh_token'] as String? ?? data['refreshToken'] as String?,
      user: data['user'] != null
          ? UserModel.fromJson(data['user'] as Map<String, dynamic>)
          : null,
      message: json['message'] as String?,
    );
  }

  @override
  String toString() =>
      'AuthResponse(success: $success, message: $message, hasToken: ${token != null})';
}

/// Response for endpoints that return a simple status + message
/// (e.g. forgot-password, reset-password, logout).
class MessageResponse {
  const MessageResponse({
    required this.success,
    required this.message,
  });

  final bool success;
  final String message;

  factory MessageResponse.fromJson(Map<String, dynamic> json) {
    return MessageResponse(
      success: json['success'] as bool? ?? true,
      message: json['message'] as String? ?? '',
    );
  }

  @override
  String toString() => 'MessageResponse(success: $success, message: $message)';
}

/// Typed wrapper so callers can pattern-match on success / failure.
class ApiResult<T> {
  const ApiResult._({
    required this.success,
    this.data,
    this.error,
    this.statusCode,
  });

  final bool success;
  final T? data;
  final String? error;
  final int? statusCode;

  factory ApiResult.ok(T data) => ApiResult._(success: true, data: data);

  factory ApiResult.fail(String error, {int? statusCode}) => ApiResult._(
        success: false,
        error: error,
        statusCode: statusCode,
      );

  /// True when the request succeeded and [data] is non-null.
  bool get hasData => success && data != null;

  @override
  String toString() =>
      success ? 'ApiResult.ok($data)' : 'ApiResult.fail($error [$statusCode])';
}
