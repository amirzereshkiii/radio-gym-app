import 'package:flutter/material.dart';

/// Centralized color constants matching the Radio Gym Design Document.
///
/// Source of truth: "Radio Gym — General Design Document"
class AppColors {
  AppColors._();

  // ── Accent ───────────────────────────────────────────────────────────────
  /// Electric lime — the brand pulse. Use sparingly: CTAs, progress, active states.
  static const Color primary = Color(0xFFC8F135);

  // ── Backgrounds ──────────────────────────────────────────────────────────
  static const Color background = Color(0xFF0E0E0E);        // Layer 0 — page
  static const Color surface = Color(0xFF1A1A1A);            // Layer 1 — cards
  static const Color surfaceElevated = Color(0xFF242424);    // Layer 2 — elevated
  static const Color surfaceModal = Color(0xFF2C2C2C);       // Layer 3 — modals

  // ── Borders ──────────────────────────────────────────────────────────────
  static const Color border = Color(0xFF2C2C2C);             // Default
  static const Color borderEmphasis = Color(0xFF3D3D3D);     // Emphasis

  // ── Text ─────────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF9A9A9A);      // Muted labels
  static const Color textTertiary = Color(0xFF555555);       // Disabled, placeholders
  static const Color textOnPrimary = Color(0xFF0E0E0E);      // Black on lime

  // ── Fitness pattern overlay ──────────────────────────────────────────────
  static const Color patternIcon = Color(0xFF3D4A1A);
  static const double patternOpacity = 0.10;

  // ── Semantic ─────────────────────────────────────────────────────────────
  static const Color error = Color(0xFFF87171);
  static const Color success = Color(0xFF4ADE80);
  static const Color warning = Color(0xFFFACC15);
  static const Color info = Color(0xFF60A5FA);

  // ── Misc ─────────────────────────────────────────────────────────────────
  static const Color divider = Color(0xFF2C2C2C);
  static const Color disabled = Color(0xFF555555);
}
