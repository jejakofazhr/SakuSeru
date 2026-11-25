import 'package:flutter/widgets.dart';

import '../../../domain/services/budget_calculator.dart';
import '../primitives/neo_surface.dart';
import '../theme/neo_theme_extension.dart';

/// Bordered envelope progress bar delegating all health/ratio math to [BudgetCalculator].
///
/// When `EnvelopeHealth.overbudget`, renders a full-width (`1.0`) crimson fill
/// so an overbudget envelope never appears visually empty (`0%`).
class NeoProgressBar extends StatelessWidget {
  final int allocated;
  final int rolloverIn;
  final int totalSpent;
  final double height;

  const NeoProgressBar({
    super.key,
    required this.allocated,
    this.rolloverIn = 0,
    required this.totalSpent,
    this.height = 10.0,
  });

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    final health = BudgetCalculator.evaluateHealth(
      allocated: allocated,
      rolloverIn: rolloverIn,
      totalSpent: totalSpent,
    );
    final ratio = BudgetCalculator.remainingRatio(
      allocated: allocated,
      rolloverIn: rolloverIn,
      totalSpent: totalSpent,
    );

    final (Color fillColor, double widthFactor) = switch (health) {
      EnvelopeHealth.safe => (neo.financeSafe, ratio),
      EnvelopeHealth.warning => (neo.financeWarning, ratio),
      EnvelopeHealth.overbudget => (neo.financeOverbudget, 1.0),
    };

    return NeoSurface(
      width: double.infinity,
      height: height,
      color: neo.surfaceMuted,
      elevation: NeoElevation.none,
      borderWidth: neo.borderThin,
      borderRadius: neo.radiusPill,
      clipBehavior: Clip.antiAlias,
      child: Align(
        alignment: Alignment.centerLeft,
        child: AnimatedFractionallySizedBox(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: Alignment.centerLeft,
          widthFactor: widthFactor,
          heightFactor: 1.0,
          child: ColoredBox(
            color: fillColor,
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}
