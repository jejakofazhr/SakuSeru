import 'dart:ui';

/// Canonical NeoBut color tokens (`docs/design.md` §2).
///
/// Architecture rule (`docs/coding-rules.md` §3): this is the ONLY file in
/// `lib/` permitted to declare raw `Color(0x...)` hex literals.
abstract final class NeoColors {
  // Base Surfaces & Ink
  static const Color surfaceCanvas = Color(0xFFFAF7F0);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF1EDE4);
  static const Color inkPrimary = Color(0xFF121212);
  static const Color inkSecondary = Color(0xFF4A4A4A);

  // Brand & Semantic Finance Accents
  static const Color brandPrimary = Color(0xFFFFD426);
  static const Color financeSafe = Color(0xFF22C55E);
  static const Color financeWarning = Color(0xFFFDE047);
  static const Color financeOverbudget = Color(0xFFFF4D6D);
  static const Color financeReward = Color(0xFFFF6B9D);
  static const Color financeSavings = Color(0xFF8B5CF6);
  static const Color financeTransport = Color(0xFF38BDF8);
  static const Color financeFood = Color(0xFFA3E635);
  static const Color financeSnack = Color(0xFFFF922B);
  static const Color financeAiGlow = Color(0xFFE9D5FF);

  // Utility
  static const Color transparent = Color(0x00000000);
}
