import 'package:flutter/widgets.dart';

import '../../../core/utils/idr_formatter.dart';
import '../icons/neo_icon.dart';
import '../icons/neo_icon_key.dart';
import '../primitives/neo_surface.dart';
import '../theme/neo_theme_extension.dart';
import '../tokens/neo_typography.dart';
import 'neo_currency_text.dart';

/// Dashboard Hero card displaying daily Safe-to-Spend (`docs/design.md` §5).
///
/// Uses Sun Yellow (`brandPrimary`) when daily budget remains and switches to
/// supportive Coral Pink (`financeReward`, zero-guilt tone) when `safeToSpendToday <= 0`.
class NeoSafeToSpendCard extends StatelessWidget {
  final int safeToSpendToday;
  final int daysUntilPayday;
  final int totalFlexibleRemaining;
  final int? streakCount;

  const NeoSafeToSpendCard({
    super.key,
    required this.safeToSpendToday,
    required this.daysUntilPayday,
    required this.totalFlexibleRemaining,
    this.streakCount,
  });

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    final hasDailyBudget = safeToSpendToday > 0;
    final surfaceColor = hasDailyBudget ? neo.brandPrimary : neo.financeReward;
    final statusDotColor = hasDailyBudget ? neo.financeSafe : neo.financeWarning;
    final statusLabel = hasDailyBudget ? 'AMAN HARI INI' : 'REHAT DULU HARI INI';

    return NeoSurface(
      width: double.infinity,
      color: surfaceColor,
      borderWidth: neo.borderHeavy,
      borderRadius: neo.radiusLg,
      elevation: NeoElevation.lg,
      padding: const EdgeInsets.all(18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Flexible(
                child: NeoSurface(
                  color: neo.surfaceCard,
                  elevation: NeoElevation.sm,
                  borderWidth: neo.borderThin,
                  borderRadius: neo.radiusPill,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      NeoSurface(
                        width: 8,
                        height: 8,
                        color: statusDotColor,
                        elevation: NeoElevation.none,
                        borderWidth: neo.borderThin,
                        borderRadius: neo.radiusPill,
                        child: const SizedBox.shrink(),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          statusLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: NeoTypography.captionBold(color: neo.inkPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (streakCount != null && streakCount! > 0) ...<Widget>[
                const SizedBox(width: 8),
                NeoSurface(
                  color: neo.surfaceCard,
                  elevation: NeoElevation.sm,
                  borderWidth: neo.borderThin,
                  borderRadius: neo.radiusPill,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      NeoIcon(
                        icon: NeoIconKey.streakFlame,
                        size: 14,
                        color: neo.financeSnack,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${streakCount!} hari',
                        style: NeoTypography.captionBold(color: neo.inkPrimary),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: <Widget>[
                NeoCurrencyText(
                  amount: safeToSpendToday,
                  scale: NeoCurrencyScale.hero,
                  color: neo.inkPrimary,
                ),
                const SizedBox(width: 6),
                Text(
                  '/ hari',
                  style: NeoTypography.bodyMd(color: neo.inkPrimary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$daysUntilPayday hari menuju gajian',
            style: NeoTypography.bodyMd(color: neo.inkPrimary),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 2,
            child: ColoredBox(color: neo.inkPrimary),
          ),
          const SizedBox(height: 10),
          Text(
            'dari ${IdrFormatter.format(totalFlexibleRemaining)} sisa pos fleksibel',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: NeoTypography.labelSm(color: neo.inkPrimary),
          ),
        ],
      ),
    );
  }
}
