import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/fitness_pattern_background.dart';
import '../providers/auth_provider.dart';
import 'pending_verification_screen.dart';

/// Multi-step coach registration (3 steps via PageView).
///
/// Step 1 — Basic info (name, email, password, confirm password)
/// Step 2 — Profile (specialty, gender, bio)
/// Step 3 — Certification upload
class CoachRegistrationScreen extends StatefulWidget {
  const CoachRegistrationScreen({super.key});

  static const String routeName = '/coach-registration';

  @override
  State<CoachRegistrationScreen> createState() =>
      _CoachRegistrationScreenState();
}

class _CoachRegistrationScreenState extends State<CoachRegistrationScreen> {
  final _pageController = PageController();
  int _currentStep = 0;

  // ── Step 1 controllers ────────────────────────────────────────────────────
  final _step1FormKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // ── Step 2 state ──────────────────────────────────────────────────────────
  final _step2FormKey = GlobalKey<FormState>();
  String? _selectedSpecialty;
  String? _selectedGender;
  final _bioController = TextEditingController();

  // Must match backend enum values exactly
  static const Map<String, String> _specialties = {
    'strength_training': 'Strength Training',
    'cardio_endurance': 'Cardio & Endurance',
    'mobility_flexibility': 'Mobility & Flexibility',
    'weight_loss': 'Weight Loss',
    'muscle_building': 'Muscle Building',
    'general_fitness': 'General Fitness',
  };

  // Must match backend enum values exactly
  static const Map<String, String> _genderOptions = {
    'male': 'Male',
    'female': 'Female',
    'prefer_not_to_say': 'Prefer not to say',
  };

  // ── Step 3 state ──────────────────────────────────────────────────────────
  String? _certificateFilePath;
  String? _certificateFileName;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _bioController.dispose();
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

  void _continueToStep3() {
    if (_selectedSpecialty == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your specialty'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_selectedGender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your gender'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_bioController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please write a short bio'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    _goToStep(2);
  }

  Future<void> _pickCertificate() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      allowMultiple: false,
    );

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _certificateFilePath = result.files.first.path;
        _certificateFileName = result.files.first.name;
      });
    }
  }

  Future<void> _submitApplication() async {
    final authProvider = context.read<AuthProvider>();
    authProvider.clearError();

    if (_certificateFilePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload your certification'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final destination = await authProvider.registerCoach(
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      confirmPassword: _confirmPasswordController.text,
      bio: _bioController.text.trim(),
      specialty: _selectedSpecialty!,
      gender: _selectedGender!,
      certificationFilePath: _certificateFilePath,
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

    Navigator.of(context).pushNamedAndRemoveUntil(
      PendingVerificationScreen.routeName,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FitnessPatternBackground(
        child: SafeArea(
          child: Column(
            children: [
              // ── Top bar ────────────────────────────────────────────────
              _buildTopBar(),

              // ── Page content ───────────────────────────────────────────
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
                    _buildStep3(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Top bar with back arrow and step indicator ──────────────────────────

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
                'STEP ${_currentStep + 1} OF 3',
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
      children: List.generate(3, (index) {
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
  // STEP 1 — Basics
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildStep1() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Form(
        key: _step1FormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 12),
            _buildProgressDots(),
            const SizedBox(height: 28),

            Text(
              "Let's start with the basics.",
              style: GoogleFonts.dmSans(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 28),

            AppTextField(
              controller: _nameController,
              label: 'Full Name',
              hint: 'Jane Doe',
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
              label: 'Email',
              hint: 'jane@example.com',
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

            const SizedBox(height: 40),

            // Pinned button at the bottom
            SafeArea(
              top: false,
              child: AppButton(
                text: 'Continue',
                onPressed: _continueToStep2,
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // STEP 2 — Profile
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildStep2() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Form(
        key: _step2FormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 12),
            _buildProgressDots(),
            const SizedBox(height: 28),

            Text(
              'Tell athletes who you are.',
              style: GoogleFonts.dmSans(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'This information helps us match you with the right clients.',
              style: GoogleFonts.dmSans(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 24),

            // ── Specialty dropdown ────────────────────────────────────────
            Text(
              'SPECIALTY',
              style: GoogleFonts.dmMono(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 8),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: _selectedSpecialty,
                  hint: Text(
                    'Select your specialty',
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  icon: const Icon(
                    Icons.keyboard_arrow_down,
                    color: AppColors.textSecondary,
                  ),
                  dropdownColor: AppColors.surface,
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                  items: _specialties.entries.map((e) {
                    return DropdownMenuItem(value: e.key, child: Text(e.value));
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedSpecialty = value);
                  },
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ── Gender selection ──────────────────────────────────────────
            Text(
              'GENDER',
              style: GoogleFonts.dmMono(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 8),

            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: _genderOptions.entries.map((entry) {
                  final isSelected = _selectedGender == entry.key;
                  final isLast = entry.key == _genderOptions.keys.last;
                  return Column(
                    children: [
                      GestureDetector(
                        onTap: () {
                          setState(() => _selectedGender = entry.key);
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 16,
                          ),
                          color: Colors.transparent,
                          child: Center(
                            child: Text(
                              entry.value,
                              style: GoogleFonts.dmSans(
                                fontSize: 14,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (!isLast)
                        const Divider(
                          height: 1,
                          color: AppColors.border,
                        ),
                    ],
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 24),

            // ── Bio textarea ─────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'BIO',
                  style: GoogleFonts.dmMono(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                    letterSpacing: 1.5,
                  ),
                ),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _bioController,
                  builder: (context, value, _) {
                    return Text(
                      '${value.text.length}/300',
                      style: GoogleFonts.dmMono(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                        letterSpacing: 1,
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),

            AppTextField(
              controller: _bioController,
              hint: 'Briefly describe your coaching philosophy and experience...',
              maxLines: 5,
              minLines: 4,
              onChanged: (value) {
                if (value.length > 300) {
                  _bioController.text = value.substring(0, 300);
                  _bioController.selection = TextSelection.fromPosition(
                    const TextPosition(offset: 300),
                  );
                }
              },
            ),

            const SizedBox(height: 32),

            AppButton(
              text: 'Continue  \u2192',
              onPressed: _continueToStep3,
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // STEP 3 — Certification
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildStep3() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          _buildProgressDots(),
          const SizedBox(height: 28),

          Text(
            'PROVE YOUR\nEXPERTISE.',
            style: GoogleFonts.dmSans(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
              letterSpacing: 1,
              height: 1.1,
            ),
          ),

          const SizedBox(height: 48),

          // ── Upload area ────────────────────────────────────────────────
          GestureDetector(
            onTap: _pickCertificate,
            child: CustomPaint(
              painter: _DashedBorderPainter(
                color: AppColors.primary,
                borderRadius: 16,
                dashWidth: 8,
                dashGap: 5,
                strokeWidth: 1.5,
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 48,
                  horizontal: 24,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.cloud_upload_outlined,
                      size: 48,
                      color: _certificateFileName != null
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _certificateFileName ?? 'Upload your certification',
                      style: GoogleFonts.dmSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _certificateFileName != null
                          ? 'Tap to change file'
                          : 'Tap to browse files or drag and drop',
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          Text(
            'Accepted formats: PDF, JPG, PNG. Max file size: 10MB.',
            style: GoogleFonts.dmSans(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 48),

          Consumer<AuthProvider>(
            builder: (context, auth, _) {
              return AppButton(
                text: 'Submit application',
                isLoading: auth.isLoading,
                onPressed: _submitApplication,
              );
            },
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ── Dashed border painter ──────────────────────────────────────────────────

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({
    required this.color,
    required this.borderRadius,
    required this.dashWidth,
    required this.dashGap,
    required this.strokeWidth,
  });

  final Color color;
  final double borderRadius;
  final double dashWidth;
  final double dashGap;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(borderRadius),
    );

    final path = Path()..addRRect(rrect);

    final dashPath = _createDashedPath(path);
    canvas.drawPath(dashPath, paint);
  }

  Path _createDashedPath(Path source) {
    final dashedPath = Path();
    for (final metric in source.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final length = dashWidth;
        dashedPath.addPath(
          metric.extractPath(distance, distance + length),
          Offset.zero,
        );
        distance += dashWidth + dashGap;
      }
    }
    return dashedPath;
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth;
}
