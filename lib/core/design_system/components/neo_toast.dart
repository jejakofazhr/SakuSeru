import 'dart:async';
import 'package:flutter/widgets.dart';

import '../icons/neo_icon.dart';
import '../icons/neo_icon_key.dart';
import '../primitives/neo_pressable.dart';
import '../primitives/neo_surface.dart';
import '../theme/neo_theme_extension.dart';
import '../tokens/neo_typography.dart';

/// Floating Ink-Black feedback banner with 4-second auto-dismiss and Sun Yellow `UNDO` action.
class NeoToast extends StatefulWidget {
  final String message;
  final VoidCallback? onUndo;
  final VoidCallback? onDismissed;
  final Duration duration;

  const NeoToast({
    super.key,
    required this.message,
    this.onUndo,
    this.onDismissed,
    this.duration = const Duration(seconds: 4),
  });

  @override
  State<NeoToast> createState() => _NeoToastState();
}

class _NeoToastState extends State<NeoToast> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void didUpdateWidget(covariant NeoToast oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration || oldWidget.message != widget.message) {
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer(widget.duration, () {
      if (mounted) {
        widget.onDismissed?.call();
      }
    });
  }

  void _handleUndo() {
    _timer?.cancel();
    widget.onUndo?.call();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;

    return NeoSurface(
      width: double.infinity,
      color: neo.inkPrimary,
      borderColor: neo.inkPrimary,
      elevation: NeoElevation.md,
      borderRadius: neo.radiusMd,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: <Widget>[
          NeoSurface(
            width: 24,
            height: 24,
            color: neo.financeSafe,
            borderColor: neo.surfaceCard,
            borderWidth: neo.borderThin,
            borderRadius: neo.radiusPill,
            elevation: NeoElevation.none,
            child: Center(
              child: NeoIcon(
                icon: NeoIconKey.check,
                size: 14,
                color: neo.inkPrimary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              widget.message,
              style: NeoTypography.bodyMd(color: neo.surfaceCard).copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (widget.onUndo != null) ...<Widget>[
            const SizedBox(width: 10),
            NeoPressable(
              onTap: _handleUndo,
              semanticLabel: 'UNDO',
              color: neo.brandPrimary,
              elevation: NeoElevation.none,
              borderWidth: neo.borderThin,
              borderRadius: neo.radiusSm,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Text(
                'UNDO',
                style: NeoTypography.captionBold(color: neo.inkPrimary),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
