import 'package:flutter/foundation.dart';

import '../../../services/api_service.dart';
import '../../../services/storage_service.dart';
import '../models/auth_response.dart';
import '../models/user_model.dart';

/// Destination the UI should navigate to after login / auto-login.
enum AuthDestination {
  /// Show the login / onboarding flow.
  login,

  /// Coach account created but not yet approved by admin.
  pendingApproval,

  /// Account has been suspended — show informational screen.
  suspended,

  /// Account rejected — show informational screen.
  rejected,

  /// Fully active coach — go to coach home.
  coachHome,

  /// Fully active athlete — go to athlete home.
  athleteHome,

  /// Fully active admin — go to admin dashboard.
  adminHome,
}

/// [ChangeNotifier] that manages authentication state for the Radio Gym app.
///
/// Exposes:
/// - [currentUser], [token], [isAuthenticated]
/// - [isLoading], [error] for UI binding
/// - Methods: [login], [registerCoach], [registerAthlete], [forgotPassword],
///   [logout], [tryAutoLogin]
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required ApiService apiService,
    required StorageService storageService,
  })  : _apiService = apiService,
        _storageService = storageService;

  final ApiService _apiService;
  final StorageService _storageService;

  // ── State ─────────────────────────────────────────────────────────────

  UserModel? _currentUser;
  String? _token;
  bool _isLoading = false;
  String? _error;

  UserModel? get currentUser => _currentUser;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _token != null && _currentUser != null;

  // ── Internal helpers ──────────────────────────────────────────────────

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? value) {
    _error = value;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Persist auth data locally and update in-memory state.
  Future<void> _handleAuthSuccess(AuthResponse auth) async {
    _token = auth.token;
    _currentUser = auth.user;

    if (auth.token != null) {
      await _storageService.saveAuthData(
        token: auth.token!,
        refreshToken: auth.refreshToken,
        user: auth.user,
      );
    }
  }

  // ── Login ─────────────────────────────────────────────────────────────

  /// Returns an [AuthDestination] the UI should navigate to, or `null` if
  /// the login failed (check [error]).
  Future<AuthDestination?> login({
    required String email,
    required String password,
  }) async {
    _setError(null);
    _setLoading(true);

    try {
      final result = await _apiService.login(
        email: email,
        password: password,
      );

      if (!result.success || result.data == null) {
        _setError(result.error ?? 'Login failed. Please try again.');
        return null;
      }

      final auth = result.data!;
      if (!auth.success) {
        _setError(auth.message ?? 'Login failed. Please try again.');
        return null;
      }

      await _handleAuthSuccess(auth);
      return _resolveDestination();
    } catch (e) {
      _setError('An unexpected error occurred. Please try again.');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  // ── Register Coach ────────────────────────────────────────────────────

  Future<AuthDestination?> registerCoach({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
    required String bio,
    required String specialty,
    required String gender,
    String? certificationFilePath,
  }) async {
    _setError(null);
    _setLoading(true);

    try {
      final result = await _apiService.registerCoach(
        fullName: fullName,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
        bio: bio,
        specialty: specialty,
        gender: gender,
        certificationFilePath: certificationFilePath,
      );

      if (!result.success || result.data == null) {
        _setError(result.error ?? 'Registration failed. Please try again.');
        return null;
      }

      final auth = result.data!;
      if (!auth.success) {
        _setError(auth.message ?? 'Registration failed. Please try again.');
        return null;
      }

      await _handleAuthSuccess(auth);
      return _resolveDestination();
    } catch (e) {
      _setError('An unexpected error occurred. Please try again.');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  // ── Register Athlete ──────────────────────────────────────────────────

  Future<AuthDestination?> registerAthlete({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
    required String fitnessGoal,
    required String fitnessLevel,
  }) async {
    _setError(null);
    _setLoading(true);

    try {
      final result = await _apiService.registerAthlete(
        fullName: fullName,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
        fitnessGoal: fitnessGoal,
        fitnessLevel: fitnessLevel,
      );

      if (!result.success || result.data == null) {
        _setError(result.error ?? 'Registration failed. Please try again.');
        return null;
      }

      final auth = result.data!;
      if (!auth.success) {
        _setError(auth.message ?? 'Registration failed. Please try again.');
        return null;
      }

      await _handleAuthSuccess(auth);
      return _resolveDestination();
    } catch (e) {
      _setError('An unexpected error occurred. Please try again.');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  // ── Forgot Password ──────────────────────────────────────────────────

  /// Returns `true` if the request was sent successfully.
  Future<bool> forgotPassword({required String email}) async {
    _setError(null);
    _setLoading(true);

    try {
      final result = await _apiService.forgotPassword(email: email);

      if (!result.success || result.data == null) {
        _setError(result.error ?? 'Could not send reset email. Please try again.');
        return false;
      }

      return result.data!.success;
    } catch (e) {
      _setError('An unexpected error occurred. Please try again.');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── Logout ────────────────────────────────────────────────────────────

  Future<void> logout() async {
    _setLoading(true);

    try {
      // Best-effort server-side logout; we clear local state regardless.
      await _apiService.logout();
    } catch (_) {
      // Swallow — we still want to clear local data.
    }

    await _storageService.clearAll();

    _currentUser = null;
    _token = null;
    _error = null;
    _setLoading(false);
  }

  // ── Auto Login ────────────────────────────────────────────────────────

  /// Attempts to restore a session from secure storage.
  ///
  /// Returns an [AuthDestination] if a valid token + user exist, or
  /// [AuthDestination.login] if the user must authenticate again.
  Future<AuthDestination> tryAutoLogin() async {
    try {
      final hasToken = await _storageService.hasToken();
      if (!hasToken) return AuthDestination.login;

      final storedToken = await _storageService.getToken();
      final storedUser = await _storageService.getUser();

      if (storedToken == null || storedUser == null) {
        await _storageService.clearAll();
        return AuthDestination.login;
      }

      _token = storedToken;
      _currentUser = storedUser;
      notifyListeners();

      // Optionally validate the token by fetching the profile from the server.
      final profileResult = await _apiService.getProfile();
      if (profileResult.success && profileResult.data != null) {
        final auth = profileResult.data!;
        if (auth.user != null) {
          _currentUser = auth.user;
          await _storageService.saveUser(_currentUser!);
          notifyListeners();
        }
      } else {
        // Token might be expired — force re-login.
        await _storageService.clearAll();
        _token = null;
        _currentUser = null;
        notifyListeners();
        return AuthDestination.login;
      }

      return _resolveDestination();
    } catch (_) {
      await _storageService.clearAll();
      _token = null;
      _currentUser = null;
      notifyListeners();
      return AuthDestination.login;
    }
  }

  // ── Routing logic ─────────────────────────────────────────────────────

  /// Maps the current user's [UserRole] + [UserStatus] to the correct
  /// post-login destination.
  AuthDestination _resolveDestination() {
    final user = _currentUser;
    if (user == null) return AuthDestination.login;

    switch (user.status) {
      case UserStatus.pending:
        return AuthDestination.pendingApproval;
      case UserStatus.suspended:
        return AuthDestination.suspended;
      case UserStatus.rejected:
        return AuthDestination.rejected;
      case UserStatus.active:
        switch (user.role) {
          case UserRole.coach:
            return AuthDestination.coachHome;
          case UserRole.athlete:
            return AuthDestination.athleteHome;
          case UserRole.admin:
            return AuthDestination.adminHome;
        }
    }
  }
}
