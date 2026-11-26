import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/neo_theme_extension.dart';
import '../tokens/neo_spacing.dart';
import 'neo_surface.dart';

/// Core NeoBut interactive tactile wrapper (`docs/design.md` §4.B).
///
/// Enforces:
/// - `>= 48x48dp` minimum hit target (`ConstrainedBox` + `HitTestBehavior.opaque`)
/// - `80ms Curves.easeOut` press translation `(dx * 0.75, dy * 0.75)`
/// - Hard shadow collapse to `NeoElevation.none` while pressed or disabled
/// - `HapticFeedback.lightImpact()` on tap & `mediumImpact()` on long-press
class NeoPressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? color;
  final NeoElevation elevation;
  final double borderRadius;
  final double? borderWidth;
  final Color? borderColor;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final bool enableHaptic;
  final String? semanticLabel;

  const NeoPressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.color,
    this.elevation = NeoElevation.md,
    this.borderRadius = 10.0,
    this.borderWidth,
    this.borderColor,
    this.padding,
    this.width,
    this.height,
    this.enableHaptic = true,
    this.semanticLabel,
  });

  @override
  State<NeoPressable> createState() => _NeoPressableState();
}

class _NeoPressableState extends State<NeoPressable> {
  bool _isPressed = false;

  bool get _isDisabled => widget.onTap == null && widget.onLongPress == null;

  @override
  void didUpdateWidget(covariant NeoPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_isDisabled && _isPressed) {
      _isPressed = false;
    }
  }

  void _setPressed(bool value) {
    if (_isPressed != value) {
      setState(() => _isPressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    final activeOffset = neo.shadowOffsetFor(widget.elevation);
    final translateOffset = (_isPressed && !_isDisabled)
        ? Offset(activeOffset.dx * 0.75, activeOffset.dy * 0.75)
        : Offset.zero;

    return Semantics(
      button: true,
      enabled: !_isDisabled,
      label: widget.semanticLabel,
      child: MouseRegion(
        cursor: _isDisabled ? SystemMouseCursors.forbidden : SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _isDisabled ? null : (_) => _setPressed(true),
          onTapUp: _isDisabled ? null : (_) => _setPressed(false),
          onTapCancel: _isDisabled ? null : () => _setPressed(false),
          onTap: widget.onTap == null
              ? null
              : () {
                  if (widget.enableHaptic) {
                    HapticFeedback.lightImpact();
                  }
                  widget.onTap!.call();
                },
          onLongPress: (_isDisabled || widget.onLongPress == null)
              ? null
              : () {
                  _setPressed(false);
                  if (widget.enableHaptic) {
                    HapticFeedback.mediumImpact();
                  }
                  widget.onLongPress?.call();
                },
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: NeoSpacing.minTouchTarget,
              minHeight: NeoSpacing.minTouchTarget,
            ),
            child: Align(
              alignment: Alignment.center,
              widthFactor: widget.width == double.infinity ? null : 1.0,
              heightFactor: widget.height == double.infinity ? null : 1.0,
              child: TweenAnimationBuilder<Offset>(
                tween: Tween<Offset>(end: translateOffset),
                duration: const Duration(milliseconds: 80),
                curve: Curves.easeOut,
                builder: (context, offset, child) => Transform.translate(
                  offset: offset,
                  child: child,
                ),
                child: NeoSurface(
                  width: widget.width,
                  height: widget.height,
                  color: _isDisabled ? neo.surfaceMuted : widget.color,
                  elevation: (_isPressed || _isDisabled)
                      ? NeoElevation.none
                      : widget.elevation,
                  borderRadius: widget.borderRadius,
                  borderWidth: widget.borderWidth,
                  borderColor: widget.borderColor,
                  padding: widget.padding,
                  child: Opacity(
                    opacity: _isDisabled ? 0.55 : 1.0,
                    child: widget.child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
