/// All backend endpoint paths and configuration for the Radio Gym API.
class ApiConstants {
  ApiConstants._();

  // ── Base ───────────────────────────────────────────────────────────────────
  static const String baseUrl = 'http://localhost:8080/api/v1';

  // ── Auth ───────────────────────────────────────────────────────────────────
  static const String login = '/auth/login';
  static const String registerCoach = '/auth/register/coach';
  static const String registerAthlete = '/auth/register/athlete';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh-token';

  // ── User / Profile ────────────────────────────────────────────────────────
  static const String profile = '/users/profile';
  static const String updateProfile = '/users/profile';
  static const String uploadAvatar = '/users/avatar';

  // ── Coaches ───────────────────────────────────────────────────────────────
  static const String coaches = '/coaches';
  static const String coachDetail = '/coaches'; // append /{id}

  // ── Athletes ──────────────────────────────────────────────────────────────
  static const String athletes = '/athletes';
  static const String athleteDetail = '/athletes'; // append /{id}

  // ── Programs / Workouts ───────────────────────────────────────────────────
  static const String programs = '/programs';
  static const String workouts = '/workouts';

  // ── Helpers ───────────────────────────────────────────────────────────────
  static String fullUrl(String path) => '$baseUrl$path';

  /// Timeout duration for HTTP requests.
  static const Duration requestTimeout = Duration(seconds: 30);
}
