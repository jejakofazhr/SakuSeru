import 'package:flutter/widgets.dart';

import '../../../core/utils/idr_formatter.dart';
import '../theme/neo_theme_extension.dart';
import '../tokens/neo_typography.dart';

enum NeoCurrencyScale { hero, card, row, compact }

/// Mandatory currency display widget enforcing `FontFeature.tabularFigures()`
/// and Unicode minus placement (`−Rp 30.000`).
class NeoCurrencyText extends StatelessWidget {
  final int amount;
  final NeoCurrencyScale scale;
  final Color? color;
  final bool showPlusSign;
  final bool showPrefix;

  const NeoCurrencyText({
    super.key,
    required this.amount,
    this.scale = NeoCurrencyScale.row,
    this.color,
    this.showPlusSign = false,
    this.showPrefix = true,
  });

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    final resolvedColor = color ?? neo.inkPrimary;

    final sign = amount < 0
        ? IdrFormatter.unicodeMinus
        : (showPlusSign && amount > 0 ? '+' : '');
    final prefix = '${sign}Rp';

    final digits = IdrFormatter.formatDigits(amount);

    final digitStyle = switch (scale) {
      NeoCurrencyScale.hero => NeoTypography.currencyHero(color: resolvedColor),
      NeoCurrencyScale.card => NeoTypography.currencyCard(color: resolvedColor),
      NeoCurrencyScale.row => NeoTypography.currencyRow(color: resolvedColor),
      NeoCurrencyScale.compact => NeoTypography.currencyCompact(color: resolvedColor),
    };

    final prefixFontSize = switch (scale) {
      NeoCurrencyScale.hero => 14.0,
      NeoCurrencyScale.card => 12.0,
      NeoCurrencyScale.row => 12.0,
      NeoCurrencyScale.compact => 11.0,
    };

    final gap = switch (scale) {
      NeoCurrencyScale.hero => 4.0,
      NeoCurrencyScale.card => 3.0,
      NeoCurrencyScale.row => 3.0,
      NeoCurrencyScale.compact => 2.0,
    };

    if (!showPrefix) {
      return Text('$sign$digits', style: digitStyle);
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: <Widget>[
        Text(
          prefix,
          style: NeoTypography.currencyPrefix(
            color: resolvedColor,
            fontSize: prefixFontSize,
          ),
        ),
        SizedBox(width: gap),
        Text(digits, style: digitStyle),
      ],
    );
  }
}
