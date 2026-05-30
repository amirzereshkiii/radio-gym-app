import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/fitness_pattern_background.dart';
import '../widgets/logo_widget.dart';
import 'athlete_registration_screen.dart';
import 'coach_registration_screen.dart';
import 'login_screen.dart';

/// Role selection screen — the user picks Coach or Athlete before registering.
class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  static const String routeName = '/role-selection';

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

enum _SelectedRole { none, coach, athlete }

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  _SelectedRole _selected = _SelectedRole.none;

  void _onRoleSelected(_SelectedRole role) {
    setState(() => _selected = role);

    // Navigate after a short delay for visual feedback
    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;

      switch (role) {
        case _SelectedRole.coach:
          Navigator.of(context)
              .pushNamed(CoachRegistrationScreen.routeName);
        case _SelectedRole.athlete:
          Navigator.of(context)
              .pushNamed(AthleteRegistrationScreen.routeName);
        case _SelectedRole.none:
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FitnessPatternBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 48),

                // ── Logo (compact / horizontal) ──────────────────────────
                const Center(
                  child: LogoWidget(
                    mode: LogoMode.compact,
                    size: 56,
                  ),
                ),

                const SizedBox(height: 48),

                // ── Heading ──────────────────────────────────────────────
                Text(
                  'What brings you here?',
                  style: GoogleFonts.dmSans(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Your role shapes your entire experience.',
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),

                const SizedBox(height: 32),

                // ── Coach card ───────────────────────────────────────────
                _RoleCard(
                  icon: Icons.people_outline,
                  title: 'Coach',
                  subtitle: 'Manage athletes and build programs.',
                  isSelected: _selected == _SelectedRole.coach,
                  onTap: () => _onRoleSelected(_SelectedRole.coach),
                ),

                const SizedBox(height: 16),

                // ── Athlete card ─────────────────────────────────────────
                _RoleCard(
                  icon: Icons.directions_run,
                  title: 'Athlete',
                  subtitle: 'Follow programs and track your progress.',
                  isSelected: _selected == _SelectedRole.athlete,
                  onTap: () => _onRoleSelected(_SelectedRole.athlete),
                ),

                const Spacer(),

                // ── Log in link ──────────────────────────────────────────
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 32),
                    child: GestureDetector(
                      onTap: () {
                        Navigator.of(context).pushNamedAndRemoveUntil(
                          LoginScreen.routeName,
                          (route) => false,
                        );
                      },
                      child: RichText(
                        text: TextSpan(
                          text: 'Already have an account?  ',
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Role card widget ──────────────────────────────────────────────────────────

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                size: 24,
              ),
            ),

            const SizedBox(width: 16),

            // Title & subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.dmSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 12),

            // Radio indicator
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
