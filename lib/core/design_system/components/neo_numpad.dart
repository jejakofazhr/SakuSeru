import 'package:flutter/widgets.dart';

import '../icons/neo_icon_key.dart';
import '../primitives/neo_pressable.dart';
import '../theme/neo_theme_extension.dart';
import '../tokens/neo_typography.dart';
import 'neo_numpad_key.dart';

/// Pure integer input controller for [NeoNumpad] with 12-digit Rupiah clamping.
class NeoNumpadController extends ValueNotifier<int> {
  static const int maxAmount = 999999999999;

  NeoNumpadController([int initialAmount = 0])
      : super(initialAmount.clamp(0, maxAmount));

  void inputDigit(int digit) {
    if (digit < 0 || digit > 9) return;
    if (value == 0 && digit == 0) return;
    if (value > (maxAmount - digit) ~/ 10) {
      value = maxAmount;
      return;
    }
    value = value * 10 + digit;
  }

  void inputTripleZero() {
    if (value <= 0) return;
    if (value > maxAmount ~/ 1000) {
      value = maxAmount;
      return;
    }
    value = value * 1000;
  }

  void addShortcut(int delta) {
    if (delta <= 0) return;
    if (value > maxAmount - delta) {
      value = maxAmount;
      return;
    }
    value = value + delta;
  }

  void backspace() {
    value = value ~/ 10;
  }

  void clear() {
    value = 0;
  }
}

/// 4x3 mechanical Rupiah keypad + Indonesian quick-add shortcuts (`+10rb..+100rb`).
class NeoNumpad extends StatelessWidget {
  final NeoNumpadController controller;
  final bool showShortcuts;

  const NeoNumpad({
    super.key,
    required this.controller,
    this.showShortcuts = true,
  });

  static const List<(String, int)> _shortcuts = <(String, int)>[
    ('+10rb', 10000),
    ('+25rb', 25000),
    ('+50rb', 50000),
    ('+100rb', 100000),
  ];

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (showShortcuts) ...<Widget>[
          Row(
            children: <Widget>[
              for (int i = 0; i < _shortcuts.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: NeoPressable(
                    onTap: () => controller.addShortcut(_shortcuts[i].$2),
                    semanticLabel: _shortcuts[i].$1,
                    width: double.infinity,
                    height: 38,
                    color: neo.surfaceMuted,
                    elevation: NeoElevation.sm,
                    borderWidth: neo.borderThin,
                    borderRadius: neo.radiusSm,
                    child: Center(
                      child: Text(
                        _shortcuts[i].$1,
                        style: NeoTypography.labelSm(color: neo.inkPrimary).copyWith(
                          fontFeatures: NeoTypography.tabularFigures,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
        ],
        _buildDigitRow(1, 2, 3),
        const SizedBox(height: 8),
        _buildDigitRow(4, 5, 6),
        const SizedBox(height: 8),
        _buildDigitRow(7, 8, 9),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            Expanded(
              child: NeoNumpadKey(
                label: '000',
                color: neo.surfaceMuted,
                onTap: controller.inputTripleZero,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: NeoNumpadKey(
                label: '0',
                onTap: () => controller.inputDigit(0),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: NeoNumpadKey(
                icon: NeoIconKey.backspace,
                color: neo.surfaceMuted,
                onTap: controller.backspace,
                onLongPress: controller.clear,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDigitRow(int a, int b, int c) {
    return Row(
      children: <Widget>[
        Expanded(
          child: NeoNumpadKey(
            label: '$a',
            onTap: () => controller.inputDigit(a),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: NeoNumpadKey(
            label: '$b',
            onTap: () => controller.inputDigit(b),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: NeoNumpadKey(
            label: '$c',
            onTap: () => controller.inputDigit(c),
          ),
        ),
      ],
    );
  }
}
