import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/screens/athlete_registration_screen.dart';
import 'features/auth/screens/coach_registration_screen.dart';
import 'features/auth/screens/forgot_password_screen.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/pending_verification_screen.dart';
import 'features/auth/screens/role_selection_screen.dart';
import 'features/splash/screens/splash_screen.dart';
import 'services/api_service.dart';
import 'services/storage_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait orientation for consistent layout.
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Style the system UI overlay to match the dark theme.
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF111111),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // ── Create services ─────────────────────────────────────────────────────
  final storageService = StorageService();
  final apiService = ApiService(storageService: storageService);

  runApp(
    RadioGymApp(
      apiService: apiService,
      storageService: storageService,
    ),
  );
}

class RadioGymApp extends StatelessWidget {
  const RadioGymApp({
    super.key,
    required this.apiService,
    required this.storageService,
  });

  final ApiService apiService;
  final StorageService storageService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(
            apiService: apiService,
            storageService: storageService,
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Radio Gym',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        initialRoute: SplashScreen.routeName,
        routes: {
          SplashScreen.routeName: (_) => const SplashScreen(),
          LoginScreen.routeName: (_) => const LoginScreen(),
          RoleSelectionScreen.routeName: (_) => const RoleSelectionScreen(),
          CoachRegistrationScreen.routeName: (_) =>
              const CoachRegistrationScreen(),
          AthleteRegistrationScreen.routeName: (_) =>
              const AthleteRegistrationScreen(),
          ForgotPasswordScreen.routeName: (_) => const ForgotPasswordScreen(),
          PendingVerificationScreen.routeName: (_) =>
              const PendingVerificationScreen(),
        },
      ),
    );
  }
}
