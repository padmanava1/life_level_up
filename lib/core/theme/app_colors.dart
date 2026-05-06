import 'package:flutter/material.dart';

abstract final class AppColors {
  // ── Base ──────────────────────────────────────────────────────
  static const Color background  = Color(0xFF0A0C14);
  static const Color surface     = Color(0xFF13151F);
  static const Color surfaceAlt  = Color(0xFF1C1E2A);

  // ── Text ──────────────────────────────────────────────────────
  static const Color textPrimary    = Color(0xFFFFFFFF);
  static const Color textSecondary  = Color(0xFF8E8EA8);
  static const Color textMuted      = Color(0xFF44445A);

  // ── Semantic ──────────────────────────────────────────────────
  static const Color success = Color(0xFF00D4A0);
  static const Color warning = Color(0xFFFF9500);
  static const Color error   = Color(0xFFFF4D6D);

  // ── Accent fallback (shared widgets only) ─────────────────────
  static const Color accent = Color(0xFFFF6B00);

  // ── Feature colors ────────────────────────────────────────────
  static const Color dashboard = Color(0xFFFF6B00); // orange
  static const Color habits    = Color(0xFF00D4A0); // teal-green
  static const Color fitness   = Color(0xFFFF4D6D); // coral-pink
  static const Color meals     = Color(0xFFFFD700); // amber-gold
  static const Color planner   = Color(0xFF4DA6FF); // sky-blue
  static const Color rewards   = Color(0xFFB76CFD); // soft violet

  // ── Feature color by nav index ────────────────────────────────
  static Color forIndex(int index) => switch (index) {
    0 => dashboard,
    1 => habits,
    2 => fitness,
    3 => meals,
    _ => planner,
  };
}
