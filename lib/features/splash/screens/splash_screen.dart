import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/fitness_pattern_background.dart';
import '../../auth/providers/auth_provider.dart';
import '../../auth/screens/login_screen.dart';
import '../../auth/screens/pending_verification_screen.dart';
import '../../auth/widgets/logo_widget.dart';

/// Splash screen shown on app launch.
///
/// Displays the Radio Gym logo over a fitness-pattern background and
/// auto-navigates after 2.5 seconds based on auth state.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const String routeName = '/';

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeIn = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();

    _navigateAfterDelay();
  }

  Future<void> _navigateAfterDelay() async {
    await Future.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;

    final authProvider = context.read<AuthProvider>();
    final destination = await authProvider.tryAutoLogin();

    if (!mounted) return;

    _navigateTo(destination);
  }

  void _navigateTo(AuthDestination destination) {
    final String routeName;

    switch (destination) {
      case AuthDestination.login:
        routeName = LoginScreen.routeName;
      case AuthDestination.pendingApproval:
        routeName = PendingVerificationScreen.routeName;
      case AuthDestination.coachHome:
        // TODO: Replace with actual coach home route when implemented
        routeName = LoginScreen.routeName;
      case AuthDestination.athleteHome:
        // TODO: Replace with actual athlete home route when implemented
        routeName = LoginScreen.routeName;
      case AuthDestination.adminHome:
        // TODO: Replace with actual admin home route when implemented
        routeName = LoginScreen.routeName;
      case AuthDestination.suspended:
        routeName = LoginScreen.routeName;
      case AuthDestination.rejected:
        routeName = LoginScreen.routeName;
    }

    Navigator.of(context).pushReplacementNamed(routeName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FitnessPatternBackground(
        child: Center(
          child: FadeTransition(
            opacity: _fadeIn,
            child: const LogoWidget(
              mode: LogoMode.full,
              size: 140,
            ),
          ),
        ),
      ),
    );
  }
}
