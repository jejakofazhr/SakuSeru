import 'package:flutter/painting.dart';

import 'neo_colors.dart';

/// Bundled offline Poppins typography & tabular-figures currency scale (`docs/design.md` §3).
abstract final class NeoTypography {
  static const String fontFamily = 'Poppins';

  static const List<FontFeature> tabularFigures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static TextStyle displayHero({Color color = NeoColors.inkPrimary}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 1.15,
        color: color,
      );

  static TextStyle headingLg({Color color = NeoColors.inkPrimary}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.25,
        color: color,
      );

  static TextStyle headingMd({Color color = NeoColors.inkPrimary}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: color,
      );

  static TextStyle titleSm({Color color = NeoColors.inkPrimary}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: color,
      );

  static TextStyle bodyMd({Color color = NeoColors.inkPrimary}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.4,
        color: color,
      );

  static TextStyle bodyRegular({Color color = NeoColors.inkSecondary}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: color,
      );

  static TextStyle labelSm({Color color = NeoColors.inkPrimary}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.25,
        color: color,
      );

  static TextStyle captionBold({Color color = NeoColors.inkPrimary}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        height: 1.2,
        color: color,
      );

  // Currency Scale (always tabular figures)
  static TextStyle currencyPrefix({
    Color color = NeoColors.inkPrimary,
    double fontSize = 12,
  }) =>
      TextStyle(
        fontFamily: fontFamily,
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        height: 1.1,
        color: color,
        fontFeatures: tabularFigures,
      );

  static TextStyle currencyHero({Color color = NeoColors.inkPrimary}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 1.1,
        color: color,
        fontFeatures: tabularFigures,
      );

  static TextStyle currencyCard({Color color = NeoColors.inkPrimary}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.15,
        color: color,
        fontFeatures: tabularFigures,
      );

  static TextStyle currencyRow({Color color = NeoColors.inkPrimary}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: color,
        fontFeatures: tabularFigures,
      );

  static TextStyle currencyCompact({Color color = NeoColors.inkPrimary}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: color,
        fontFeatures: tabularFigures,
      );
}
