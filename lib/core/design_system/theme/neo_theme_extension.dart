import 'dart:ui' show lerpDouble;
import 'package:material_ui/material_ui.dart';

import '../tokens/neo_colors.dart';
import '../tokens/neo_spacing.dart';
import '../tokens/neo_typography.dart';

/// Neo-Brutalism hard-offset shadow levels (`blurRadius: 0`, `spreadRadius: 0`).
enum NeoElevation { none, sm, md, lg }

class NeoTheme extends ThemeExtension<NeoTheme> {
  final Color surfaceCanvas;
  final Color surfaceCard;
  final Color surfaceMuted;
  final Color inkPrimary;
  final Color inkSecondary;
  final Color brandPrimary;
  final Color financeSafe;
  final Color financeWarning;
  final Color financeOverbudget;
  final Color financeReward;
  final Color financeSavings;
  final Color financeTransport;
  final Color financeFood;
  final Color financeSnack;
  final Color financeAiGlow;

  final double borderThin;
  final double borderStandard;
  final double borderHeavy;

  final double radiusSm;
  final double radiusMd;
  final double radiusLg;
  final double radiusPill;

  const NeoTheme({
    required this.surfaceCanvas,
    required this.surfaceCard,
    required this.surfaceMuted,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.brandPrimary,
    required this.financeSafe,
    required this.financeWarning,
    required this.financeOverbudget,
    required this.financeReward,
    required this.financeSavings,
    required this.financeTransport,
    required this.financeFood,
    required this.financeSnack,
    required this.financeAiGlow,
    required this.borderThin,
    required this.borderStandard,
    required this.borderHeavy,
    required this.radiusSm,
    required this.radiusMd,
    required this.radiusLg,
    required this.radiusPill,
  });

  const NeoTheme.standard()
      : surfaceCanvas = NeoColors.surfaceCanvas,
        surfaceCard = NeoColors.surfaceCard,
        surfaceMuted = NeoColors.surfaceMuted,
        inkPrimary = NeoColors.inkPrimary,
        inkSecondary = NeoColors.inkSecondary,
        brandPrimary = NeoColors.brandPrimary,
        financeSafe = NeoColors.financeSafe,
        financeWarning = NeoColors.financeWarning,
        financeOverbudget = NeoColors.financeOverbudget,
        financeReward = NeoColors.financeReward,
        financeSavings = NeoColors.financeSavings,
        financeTransport = NeoColors.financeTransport,
        financeFood = NeoColors.financeFood,
        financeSnack = NeoColors.financeSnack,
        financeAiGlow = NeoColors.financeAiGlow,
        borderThin = NeoSpacing.borderThin,
        borderStandard = NeoSpacing.borderStandard,
        borderHeavy = NeoSpacing.borderHeavy,
        radiusSm = NeoSpacing.radiusSm,
        radiusMd = NeoSpacing.radiusMd,
        radiusLg = NeoSpacing.radiusLg,
        radiusPill = NeoSpacing.radiusPill;

  /// Resolves a persisted `color_token` (`envelopes.color_token`) to its theme color.
  Color accentForToken(String token) {
    return switch (token) {
      'brandPrimary' => brandPrimary,
      'financeSafe' => financeSafe,
      'financeWarning' => financeWarning,
      'financeOverbudget' => financeOverbudget,
      'financeReward' => financeReward,
      'financeSavings' => financeSavings,
      'financeTransport' => financeTransport,
      'financeFood' => financeFood,
      'financeSnack' => financeSnack,
      'financeAiGlow' => financeAiGlow,
      _ => surfaceMuted,
    };
  }

  Offset shadowOffsetFor(NeoElevation elevation) {
    return switch (elevation) {
      NeoElevation.none => Offset.zero,
      NeoElevation.sm => const Offset(2, 2),
      NeoElevation.md => const Offset(4, 4),
      NeoElevation.lg => const Offset(6, 6),
    };
  }

  static ThemeData lightThemeData() {
    const neo = NeoTheme.standard();
    return ThemeData(
      useMaterial3: true,
      fontFamily: NeoTypography.fontFamily,
      scaffoldBackgroundColor: neo.surfaceCanvas,
      splashFactory: NoSplash.splashFactory,
      highlightColor: NeoColors.transparent,
      splashColor: NeoColors.transparent,
      colorScheme: ColorScheme.light(
        primary: neo.brandPrimary,
        onPrimary: neo.inkPrimary,
        secondary: neo.financeReward,
        onSecondary: neo.inkPrimary,
        surface: neo.surfaceCard,
        onSurface: neo.inkPrimary,
        error: neo.financeOverbudget,
        onError: neo.inkPrimary,
      ),
      extensions: const <ThemeExtension<dynamic>>[neo],
    );
  }

  @override
  NeoTheme copyWith({
    Color? surfaceCanvas,
    Color? surfaceCard,
    Color? surfaceMuted,
    Color? inkPrimary,
    Color? inkSecondary,
    Color? brandPrimary,
    Color? financeSafe,
    Color? financeWarning,
    Color? financeOverbudget,
    Color? financeReward,
    Color? financeSavings,
    Color? financeTransport,
    Color? financeFood,
    Color? financeSnack,
    Color? financeAiGlow,
    double? borderThin,
    double? borderStandard,
    double? borderHeavy,
    double? radiusSm,
    double? radiusMd,
    double? radiusLg,
    double? radiusPill,
  }) {
    return NeoTheme(
      surfaceCanvas: surfaceCanvas ?? this.surfaceCanvas,
      surfaceCard: surfaceCard ?? this.surfaceCard,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      inkPrimary: inkPrimary ?? this.inkPrimary,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      brandPrimary: brandPrimary ?? this.brandPrimary,
      financeSafe: financeSafe ?? this.financeSafe,
      financeWarning: financeWarning ?? this.financeWarning,
      financeOverbudget: financeOverbudget ?? this.financeOverbudget,
      financeReward: financeReward ?? this.financeReward,
      financeSavings: financeSavings ?? this.financeSavings,
      financeTransport: financeTransport ?? this.financeTransport,
      financeFood: financeFood ?? this.financeFood,
      financeSnack: financeSnack ?? this.financeSnack,
      financeAiGlow: financeAiGlow ?? this.financeAiGlow,
      borderThin: borderThin ?? this.borderThin,
      borderStandard: borderStandard ?? this.borderStandard,
      borderHeavy: borderHeavy ?? this.borderHeavy,
      radiusSm: radiusSm ?? this.radiusSm,
      radiusMd: radiusMd ?? this.radiusMd,
      radiusLg: radiusLg ?? this.radiusLg,
      radiusPill: radiusPill ?? this.radiusPill,
    );
  }

  @override
  NeoTheme lerp(covariant ThemeExtension<NeoTheme>? other, double t) {
    if (other is! NeoTheme) return this;
    return NeoTheme(
      surfaceCanvas: Color.lerp(surfaceCanvas, other.surfaceCanvas, t) ?? surfaceCanvas,
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t) ?? surfaceCard,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t) ?? surfaceMuted,
      inkPrimary: Color.lerp(inkPrimary, other.inkPrimary, t) ?? inkPrimary,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t) ?? inkSecondary,
      brandPrimary: Color.lerp(brandPrimary, other.brandPrimary, t) ?? brandPrimary,
      financeSafe: Color.lerp(financeSafe, other.financeSafe, t) ?? financeSafe,
      financeWarning: Color.lerp(financeWarning, other.financeWarning, t) ?? financeWarning,
      financeOverbudget: Color.lerp(financeOverbudget, other.financeOverbudget, t) ?? financeOverbudget,
      financeReward: Color.lerp(financeReward, other.financeReward, t) ?? financeReward,
      financeSavings: Color.lerp(financeSavings, other.financeSavings, t) ?? financeSavings,
      financeTransport: Color.lerp(financeTransport, other.financeTransport, t) ?? financeTransport,
      financeFood: Color.lerp(financeFood, other.financeFood, t) ?? financeFood,
      financeSnack: Color.lerp(financeSnack, other.financeSnack, t) ?? financeSnack,
      financeAiGlow: Color.lerp(financeAiGlow, other.financeAiGlow, t) ?? financeAiGlow,
      borderThin: lerpDouble(borderThin, other.borderThin, t) ?? borderThin,
      borderStandard: lerpDouble(borderStandard, other.borderStandard, t) ?? borderStandard,
      borderHeavy: lerpDouble(borderHeavy, other.borderHeavy, t) ?? borderHeavy,
      radiusSm: lerpDouble(radiusSm, other.radiusSm, t) ?? radiusSm,
      radiusMd: lerpDouble(radiusMd, other.radiusMd, t) ?? radiusMd,
      radiusLg: lerpDouble(radiusLg, other.radiusLg, t) ?? radiusLg,
      radiusPill: lerpDouble(radiusPill, other.radiusPill, t) ?? radiusPill,
    );
  }
}

extension NeoThemeContextX on BuildContext {
  NeoTheme get neoTheme =>
      Theme.of(this).extension<NeoTheme>() ?? const NeoTheme.standard();
}
