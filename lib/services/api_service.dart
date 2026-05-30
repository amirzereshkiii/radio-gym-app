import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/constants/api_constants.dart';
import '../features/auth/models/auth_response.dart';
import 'storage_service.dart';

/// Centralized HTTP service for all Radio Gym API communication.
class ApiService {
  ApiService({
    http.Client? client,
    required this.storageService,
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final StorageService storageService;

  // ── Helpers ─────────────────────────────────────────────────────────────

  Uri _uri(String path) => Uri.parse(ApiConstants.fullUrl(path));

  Future<Map<String, String>> _headers({bool authenticated = false}) async {
    final headers = <String, String>{
      HttpHeaders.contentTypeHeader: 'application/json',
      HttpHeaders.acceptHeader: 'application/json',
    };

    if (authenticated) {
      final token = await storageService.getToken();
      if (token != null && token.isNotEmpty) {
        headers[HttpHeaders.authorizationHeader] = 'Bearer $token';
      }
    }

    return headers;
  }

  /// Parses the response body and extracts error messages from the backend's
  /// nested error format: {"error": {"code": "...", "message": "..."}}.
  Map<String, dynamic> _parseResponse(http.Response response) {
    final Map<String, dynamic> body;
    try {
      body = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw 'Unexpected response format (status ${response.statusCode})';
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }

    // Backend error format: {"error": {"code": "...", "message": "..."}}
    if (body.containsKey('error') && body['error'] is Map) {
      final errorObj = body['error'] as Map<String, dynamic>;
      final message = errorObj['message'] as String? ??
          'Request failed with status ${response.statusCode}';
      throw message;
    }

    // Fallback for simple error formats
    final message = body['message'] as String? ??
        'Request failed with status ${response.statusCode}';
    throw message;
  }

  // ── Auth: Login ─────────────────────────────────────────────────────────

  Future<ApiResult<AuthResponse>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client
          .post(
            _uri(ApiConstants.login),
            headers: await _headers(),
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(ApiConstants.requestTimeout);

      final json = _parseResponse(response);
      return ApiResult.ok(AuthResponse.fromJson(json));
    } catch (e) {
      return ApiResult.fail(_errorMessage(e));
    }
  }

  // ── Auth: Register Coach (multipart — includes certification file) ────

  Future<ApiResult<AuthResponse>> registerCoach({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
    required String bio,
    required String specialty,
    required String gender,
    String? certificationFilePath,
  }) async {
    try {
      final request =
          http.MultipartRequest('POST', _uri(ApiConstants.registerCoach));

      // Text fields — must match backend exactly
      request.fields['full_name'] = fullName;
      request.fields['email'] = email;
      request.fields['password'] = password;
      request.fields['confirm_password'] = confirmPassword;
      request.fields['bio'] = bio;
      request.fields['specialty'] = specialty;
      request.fields['gender'] = gender;

      // Certification file — field name must be "certification"
      if (certificationFilePath != null && certificationFilePath.isNotEmpty) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'certification',
            certificationFilePath,
          ),
        );
      }

      // Headers (no Content-Type — the multipart encoder sets it).
      request.headers[HttpHeaders.acceptHeader] = 'application/json';

      final streamed = await _client.send(request).timeout(
            ApiConstants.requestTimeout,
          );
      final response = await http.Response.fromStream(streamed);
      final json = _parseResponse(response);
      return ApiResult.ok(AuthResponse.fromJson(json));
    } catch (e) {
      return ApiResult.fail(_errorMessage(e));
    }
  }

  // ── Auth: Register Athlete ────────────────────────────────────────────

  Future<ApiResult<AuthResponse>> registerAthlete({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
    required String fitnessGoal,
    required String fitnessLevel,
  }) async {
    try {
      final response = await _client
          .post(
            _uri(ApiConstants.registerAthlete),
            headers: await _headers(),
            body: jsonEncode({
              'full_name': fullName,
              'email': email,
              'password': password,
              'confirm_password': confirmPassword,
              'fitness_goal': fitnessGoal,
              'fitness_level': fitnessLevel,
            }),
          )
          .timeout(ApiConstants.requestTimeout);

      final json = _parseResponse(response);
      return ApiResult.ok(AuthResponse.fromJson(json));
    } catch (e) {
      return ApiResult.fail(_errorMessage(e));
    }
  }

  // ── Auth: Forgot Password ────────────────────────────────────────────

  Future<ApiResult<MessageResponse>> forgotPassword({
    required String email,
  }) async {
    try {
      final response = await _client
          .post(
            _uri(ApiConstants.forgotPassword),
            headers: await _headers(),
            body: jsonEncode({'email': email}),
          )
          .timeout(ApiConstants.requestTimeout);

      final json = _parseResponse(response);
      return ApiResult.ok(MessageResponse.fromJson(json));
    } catch (e) {
      return ApiResult.fail(_errorMessage(e));
    }
  }

  // ── Auth: Reset Password ─────────────────────────────────────────────

  Future<ApiResult<MessageResponse>> resetPassword({
    required String token,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      final response = await _client
          .post(
            _uri(ApiConstants.resetPassword),
            headers: await _headers(),
            body: jsonEncode({
              'token': token,
              'password': password,
              'confirm_password': confirmPassword,
            }),
          )
          .timeout(ApiConstants.requestTimeout);

      final json = _parseResponse(response);
      return ApiResult.ok(MessageResponse.fromJson(json));
    } catch (e) {
      return ApiResult.fail(_errorMessage(e));
    }
  }

  // ── Auth: Logout ─────────────────────────────────────────────────────

  Future<ApiResult<MessageResponse>> logout() async {
    try {
      final response = await _client
          .post(
            _uri(ApiConstants.logout),
            headers: await _headers(authenticated: true),
          )
          .timeout(ApiConstants.requestTimeout);

      final json = _parseResponse(response);
      return ApiResult.ok(MessageResponse.fromJson(json));
    } catch (e) {
      return ApiResult.fail(_errorMessage(e));
    }
  }

  // ── Auth: Get Profile ────────────────────────────────────────────────

  Future<ApiResult<AuthResponse>> getProfile() async {
    try {
      final response = await _client
          .get(
            _uri(ApiConstants.profile),
            headers: await _headers(authenticated: true),
          )
          .timeout(ApiConstants.requestTimeout);

      final json = _parseResponse(response);
      return ApiResult.ok(AuthResponse.fromJson(json));
    } catch (e) {
      return ApiResult.fail(_errorMessage(e));
    }
  }

  // ── Error formatting ────────────────────────────────────────────────

  String _errorMessage(Object e) {
    if (e is SocketException) {
      return 'No internet connection. Please try again.';
    }
    if (e is HttpException) {
      return 'Network error. Please try again.';
    }
    if (e is FormatException) {
      return 'Invalid server response.';
    }
    return e.toString();
  }
}
