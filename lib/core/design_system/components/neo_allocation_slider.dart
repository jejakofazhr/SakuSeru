import 'package:flutter/widgets.dart';

import '../../utils/idr_formatter.dart';
import '../primitives/neo_surface.dart';
import '../theme/neo_theme_extension.dart';

/// Draggable allocation slider that maps pointer position to Rupiah with
/// integer arithmetic only (`docs/coding-rules.md` §3.2).
class NeoAllocationSlider extends StatelessWidget {
  final int value;
  final int max;
  final ValueChanged<int> onChanged;
  final int step;
  final Color? accentColor;
  final String semanticLabel;

  const NeoAllocationSlider({
    super.key,
    required this.value,
    required this.max,
    required this.onChanged,
    this.step = 10000,
    this.accentColor,
    required this.semanticLabel,
  }) : assert(step > 0, 'step must be positive');

  static const double _height = 48;
  static const double _trackHeight = 10;
  static const double _thumbSize = 24;

  int _clamped(int amount) => amount.clamp(0, max < 0 ? 0 : max);

  void _report(double dx, int widthPx) {
    if (max <= 0 || widthPx <= 0) {
      onChanged(0);
      return;
    }
    final dxPx = dx.round().clamp(0, widthPx);
    if (dxPx >= widthPx) {
      onChanged(max);
      return;
    }
    final raw = max * dxPx ~/ widthPx;
    final snapped = ((raw + step ~/ 2) ~/ step) * step;
    onChanged(_clamped(snapped));
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    final fillColor = accentColor ?? neo.brandPrimary;

    return Semantics(
      slider: true,
      excludeSemantics: true,
      label: semanticLabel,
      value: IdrFormatter.format(value),
      increasedValue: IdrFormatter.format(_clamped(value + step)),
      decreasedValue: IdrFormatter.format(_clamped(value - step)),
      onIncrease: () => onChanged(_clamped(value + step)),
      onDecrease: () => onChanged(_clamped(value - step)),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final widthPx = constraints.maxWidth.isFinite ? constraints.maxWidth.round() : 0;
          final fillPx = (max > 0 && widthPx > 0) ? (_clamped(value) * widthPx ~/ max) : 0;
          final thumbLeft = (fillPx - _thumbSize ~/ 2)
              .clamp(0, widthPx > _thumbSize ? widthPx - _thumbSize.toInt() : 0)
              .toDouble();

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (details) => _report(details.localPosition.dx, widthPx),
            onHorizontalDragUpdate: (details) =>
                _report(details.localPosition.dx, widthPx),
            child: SizedBox(
              height: _height,
              width: double.infinity,
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Positioned(
                    left: 0,
                    right: 0,
                    top: (_height - _trackHeight) / 2,
                    height: _trackHeight,
                    child: NeoSurface(
                      color: neo.surfaceMuted,
                      elevation: NeoElevation.none,
                      borderWidth: neo.borderThin,
                      borderRadius: neo.radiusPill,
                      clipBehavior: Clip.antiAlias,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: SizedBox(
                          width: fillPx.toDouble(),
                          child: ColoredBox(
                            color: fillColor,
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: thumbLeft,
                    top: (_height - _thumbSize) / 2,
                    child: NeoSurface(
                      width: _thumbSize,
                      height: _thumbSize,
                      color: neo.surfaceCard,
                      elevation: NeoElevation.sm,
                      borderRadius: neo.radiusPill,
                      child: const SizedBox.shrink(),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
