import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/fitness_pattern_background.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';

/// Multi-step athlete registration (2 steps via PageView).
///
/// Step 1 — Account creation (name, email, password, confirm password)
/// Step 2 — Training profile (primary goal, experience level)
class AthleteRegistrationScreen extends StatefulWidget {
  const AthleteRegistrationScreen({super.key});

  static const String routeName = '/athlete-registration';

  @override
  State<AthleteRegistrationScreen> createState() =>
      _AthleteRegistrationScreenState();
}

class _AthleteRegistrationScreenState extends State<AthleteRegistrationScreen> {
  final _pageController = PageController();
  int _currentStep = 0;

  // ── Step 1 controllers ────────────────────────────────────────────────────
  final _step1FormKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // ── Step 2 state ──────────────────────────────────────────────────────────
  String? _selectedGoal;
  String? _selectedLevel;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _goToStep(int step) {
    _pageController.animateToPage(
      step,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    setState(() => _currentStep = step);
  }

  void _handleBack() {
    if (_currentStep > 0) {
      _goToStep(_currentStep - 1);
    } else {
      Navigator.of(context).pop();
    }
  }

  void _continueToStep2() {
    if (!(_step1FormKey.currentState?.validate() ?? false)) return;
    _goToStep(1);
  }

  Future<void> _handleSubmit() async {
    if (_selectedGoal == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your primary goal'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_selectedLevel == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your experience level'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();
    authProvider.clearError();

    final destination = await authProvider.registerAthlete(
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      confirmPassword: _confirmPasswordController.text,
      fitnessGoal: _selectedGoal!,
      fitnessLevel: _selectedLevel!,
    );

    if (!mounted) return;

    if (destination == null) {
      final error =
          authProvider.error ?? 'Registration failed. Please try again.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Navigate based on destination
    switch (destination) {
      case AuthDestination.athleteHome:
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/athlete-home',
          (route) => false,
        );
      case AuthDestination.pendingApproval:
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/pending-verification',
          (route) => false,
        );
      default:
        Navigator.of(context).pushNamedAndRemoveUntil(
          LoginScreen.routeName,
          (route) => false,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FitnessPatternBackground(
        child: SafeArea(
          child: Column(
            children: [
              // ── Top bar ──────────────────────────────────────────────
              _buildTopBar(),

              // ── Page content ─────────────────────────────────────────
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (index) {
                    setState(() => _currentStep = index);
                  },
                  children: [
                    _buildStep1(),
                    _buildStep2(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Top bar ──────────────────────────────────────────────────────────────

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          IconButton(
            onPressed: _handleBack,
            icon: const Icon(
              Icons.arrow_back,
              color: AppColors.textPrimary,
            ),
          ),
          Expanded(
            child: Center(
              child: Text(
                'Step ${_currentStep + 1} of 2',
                style: GoogleFonts.dmMono(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(width: 48), // balance the back button
        ],
      ),
    );
  }

  // ── Progress dots ──────────────────────────────────────────────────────

  Widget _buildProgressDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(2, (index) {
        final isActive = index <= _currentStep;
        return Container(
          width: 10,
          height: 10,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? AppColors.primary : AppColors.border,
          ),
        );
      }),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // STEP 1 — Create your account
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildStep1() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Form(
        key: _step1FormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),
            _buildProgressDots(),
            const SizedBox(height: 28),

            Text(
              'Create your account',
              style: GoogleFonts.dmSans(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              'Step 1 of 2',
              style: GoogleFonts.dmSans(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 28),

            AppTextField(
              controller: _nameController,
              label: 'Full Name',
              hint: 'John Doe',
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your name';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            AppTextField(
              controller: _emailController,
              label: 'Email Address',
              hint: 'john@example.com',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your email';
                }
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                    .hasMatch(value.trim())) {
                  return 'Please enter a valid email';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            AppTextField(
              controller: _passwordController,
              label: 'Password',
              obscureText: true,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a password';
                }
                if (value.length < 8) {
                  return 'Password must be at least 8 characters';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            AppTextField(
              controller: _confirmPasswordController,
              label: 'Confirm Password',
              obscureText: true,
              textInputAction: TextInputAction.done,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please confirm your password';
                }
                if (value != _passwordController.text) {
                  return 'Passwords do not match';
                }
                return null;
              },
            ),

            const SizedBox(height: 32),

            AppButton(
              text: 'Continue  \u2192',
              onPressed: _continueToStep2,
            ),

            const SizedBox(height: 20),

            // ── Log in link ───────────────────────────────────────────
            Center(
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    LoginScreen.routeName,
                    (route) => false,
                  );
                },
                child: RichText(
                  text: TextSpan(
                    text: 'Already have an account? ',
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                    children: [
                      TextSpan(
                        text: 'Log in',
                        style: GoogleFonts.dmSans(
                          fontSize: 14,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // STEP 2 — Training profile
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildStep2() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          _buildProgressDots(),
          const SizedBox(height: 28),

          Text(
            'Tell us about your training.',
            style: GoogleFonts.dmSans(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 24),

          // ── Your Primary Goal ────────────────────────────────────────
          Text(
            'Your Primary Goal',
            style: GoogleFonts.dmSans(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 16),

          _buildGoalGrid(),

          const SizedBox(height: 28),

          // ── Current Experience Level ─────────────────────────────────
          Text(
            'Current Experience Level',
            style: GoogleFonts.dmSans(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 16),

          _buildLevelCard(
            title: 'Beginner',
            subtitle: 'New to structured training.',
            value: 'beginner',
          ),
          const SizedBox(height: 10),
          _buildLevelCard(
            title: 'Intermediate',
            subtitle: 'Consistent training for 6+ months.',
            value: 'intermediate',
          ),
          const SizedBox(height: 10),
          _buildLevelCard(
            title: 'Advanced',
            subtitle: 'Years of dedicated training.',
            value: 'advanced',
          ),

          const SizedBox(height: 32),

          Consumer<AuthProvider>(
            builder: (context, auth, _) {
              return AppButton(
                text: 'Start training',
                isLoading: auth.isLoading,
                onPressed: _handleSubmit,
              );
            },
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ── Goal grid (2x2) ───────────────────────────────────────────────────

  Widget _buildGoalGrid() {
    // Values must match backend enums exactly
    const goals = [
      _GoalItem(
        icon: Icons.fitness_center,
        label: 'Build Muscle',
        value: 'build_muscle',
      ),
      _GoalItem(
        icon: Icons.monitor_weight_outlined,
        label: 'Weight Loss',
        value: 'lose_weight',
      ),
      _GoalItem(
        icon: Icons.directions_run,
        label: 'Athletic\nPerformance',
        value: 'improve_endurance',
      ),
      _GoalItem(
        icon: Icons.self_improvement,
        label: 'Flexibility',
        value: 'increase_flexibility',
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.2,
      children: goals.map((goal) {
        final isSelected = _selectedGoal == goal.value;
        return GestureDetector(
          onTap: () {
            setState(() => _selectedGoal = goal.value);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.border,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  goal.icon,
                  size: 32,
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
                const SizedBox(height: 10),
                Text(
                  goal.label,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // ── Experience level card ──────────────────────────────────────────────

  Widget _buildLevelCard({
    required String title,
    required String subtitle,
    required String value,
  }) {
    final isSelected = _selectedLevel == value;

    return GestureDetector(
      onTap: () {
        setState(() => _selectedLevel = value);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(
              title,
              style: GoogleFonts.dmSans(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: isSelected
                    ? AppColors.primary
                    : AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                subtitle,
                style: GoogleFonts.dmSans(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Data class for goal items ─────────────────────────────────────────────

class _GoalItem {
  const _GoalItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;
}
