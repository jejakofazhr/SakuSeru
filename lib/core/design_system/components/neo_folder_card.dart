import 'package:flutter/widgets.dart';

import '../../../core/utils/idr_formatter.dart';
import '../../../domain/services/budget_calculator.dart';
import '../icons/neo_icon_key.dart';
import '../primitives/neo_pressable.dart';
import '../primitives/neo_surface.dart';
import '../theme/neo_theme_extension.dart';
import '../tokens/neo_typography.dart';
import 'neo_currency_text.dart';
import 'neo_icon_badge.dart';
import 'neo_progress_bar.dart';

/// Signature NeoBut Tabbed Folder Envelope Card (`docs/design.md` §5 & `NeoBut.figcraft`).
class NeoFolderCard extends StatelessWidget {
  final String name;
  final NeoIconKey icon;
  final Color accentColor;
  final int allocated;
  final int rolloverIn;
  final int totalSpent;
  final VoidCallback? onTap;

  const NeoFolderCard({
    super.key,
    required this.name,
    required this.icon,
    required this.accentColor,
    required this.allocated,
    this.rolloverIn = 0,
    required this.totalSpent,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    final remaining = BudgetCalculator.remainingAmount(
      allocated: allocated,
      rolloverIn: rolloverIn,
      totalSpent: totalSpent,
    );
    final ratio = BudgetCalculator.remainingRatio(
      allocated: allocated,
      rolloverIn: rolloverIn,
      totalSpent: totalSpent,
    );
    final health = BudgetCalculator.evaluateHealth(
      allocated: allocated,
      rolloverIn: rolloverIn,
      totalSpent: totalSpent,
    );

    final isOverbudget = health == EnvelopeHealth.overbudget;
    final tabLabel = isOverbudget ? 'JEBOL' : '${(ratio * 100).round()}%';
    final tabFill = isOverbudget ? neo.financeOverbudget : accentColor;
    final effectiveLimit = allocated + rolloverIn;

    final tab = Padding(
      padding: const EdgeInsets.only(left: 10),
      child: NeoSurface(
        color: tabFill,
        elevation: NeoElevation.none,
        customBorderRadius: BorderRadius.vertical(
          top: Radius.circular(neo.radiusSm),
        ),
        customBorder: Border(
          top: BorderSide(color: neo.inkPrimary, width: neo.borderStandard),
          left: BorderSide(color: neo.inkPrimary, width: neo.borderStandard),
          right: BorderSide(color: neo.inkPrimary, width: neo.borderStandard),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: Text(
          tabLabel,
          style: NeoTypography.captionBold(color: neo.inkPrimary),
        ),
      ),
    );

    final cardContent = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            NeoIconBadge(
              icon: icon,
              backgroundColor: accentColor,
              size: 32,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: NeoTypography.titleSm(color: neo.inkPrimary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: NeoCurrencyText(
            amount: remaining,
            scale: NeoCurrencyScale.card,
            color: isOverbudget ? neo.financeOverbudget : neo.inkPrimary,
          ),
        ),
        const SizedBox(height: 8),
        NeoProgressBar(
          allocated: allocated,
          rolloverIn: rolloverIn,
          totalSpent: totalSpent,
          height: 10,
        ),
        const SizedBox(height: 6),
        Text(
          'dari ${IdrFormatter.format(effectiveLimit)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: NeoTypography.labelSm(color: neo.inkSecondary).copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );

    final body = onTap != null
        ? NeoPressable(
            onTap: onTap,
            semanticLabel: 'Pos $name',
            width: double.infinity,
            color: neo.surfaceCard,
            elevation: NeoElevation.md,
            borderRadius: neo.radiusMd,
            padding: const EdgeInsets.all(14),
            child: cardContent,
          )
        : NeoSurface(
            width: double.infinity,
            color: neo.surfaceCard,
            elevation: NeoElevation.md,
            borderRadius: neo.radiusMd,
            padding: const EdgeInsets.all(14),
            child: cardContent,
          );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        tab,
        body,
      ],
    );
  }
}
