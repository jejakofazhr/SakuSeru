import 'package:flutter/widgets.dart';

import '../theme/neo_theme_extension.dart';

/// Core NeoBut visual container (`docs/design.md` §4.A).
///
/// The single primitive responsible for painting solid ink borders and
/// zero-blur hard-offset shadows.
class NeoSurface extends StatelessWidget {
  final Widget child;
  final Color? color;
  final NeoElevation elevation;
  final double borderRadius;
  final BorderRadiusGeometry? customBorderRadius;
  final double? borderWidth;
  final Color? borderColor;
  final BoxBorder? customBorder;
  final Color? shadowColor;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final Clip clipBehavior;

  const NeoSurface({
    super.key,
    required this.child,
    this.color,
    this.elevation = NeoElevation.md,
    this.borderRadius = 12.0,
    this.customBorderRadius,
    this.borderWidth,
    this.borderColor,
    this.customBorder,
    this.shadowColor,
    this.padding,
    this.width,
    this.height,
    this.clipBehavior = Clip.none,
  });

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    final offset = neo.shadowOffsetFor(elevation);

    return Container(
      width: width,
      height: height,
      padding: padding,
      clipBehavior: clipBehavior,
      decoration: BoxDecoration(
        color: color ?? neo.surfaceCard,
        borderRadius: customBorderRadius ?? BorderRadius.circular(borderRadius),
        border: customBorder ??
            Border.all(
              color: borderColor ?? neo.inkPrimary,
              width: borderWidth ?? neo.borderStandard,
            ),
        boxShadow: offset == Offset.zero
            ? null
            : <BoxShadow>[
                BoxShadow(
                  color: shadowColor ?? neo.inkPrimary,
                  offset: offset,
                  blurRadius: 0,
                  spreadRadius: 0,
                ),
              ],
      ),
      child: child,
    );
  }
}
