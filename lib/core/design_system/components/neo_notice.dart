import 'package:flutter/widgets.dart';

import '../components/neo_button.dart';
import '../icons/neo_icon.dart';
import '../icons/neo_icon_key.dart';
import '../primitives/neo_surface.dart';
import '../theme/neo_theme_extension.dart';
import '../tokens/neo_typography.dart';

enum NeoNoticeTone { info, warning, error }

/// Inline banner for info, warning and error messages with an optional action.
class NeoNotice extends StatelessWidget {
  final String message;
  final NeoNoticeTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;

  const NeoNotice({
    super.key,
    required this.message,
    this.tone = NeoNoticeTone.info,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    final toneColor = switch (tone) {
      NeoNoticeTone.info => neo.brandPrimary,
      NeoNoticeTone.warning => neo.financeWarning,
      NeoNoticeTone.error => neo.financeOverbudget,
    };

    return NeoSurface(
      width: double.infinity,
      color: neo.surfaceCard,
      borderColor: toneColor,
      shadowColor: toneColor,
      elevation: NeoElevation.sm,
      borderRadius: neo.radiusMd,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              NeoSurface(
                width: 28,
                height: 28,
                color: toneColor,
                elevation: NeoElevation.none,
                borderWidth: neo.borderThin,
                borderRadius: neo.radiusSm,
                child: Center(
                  child: NeoIcon(
                    icon: NeoIconKey.bell,
                    size: 16,
                    color: neo.inkPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: NeoTypography.bodyMd(color: neo.inkPrimary),
                ),
              ),
            ],
          ),
          if (actionLabel != null) ...<Widget>[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: NeoButton(
                label: actionLabel!,
                onPressed: onAction,
                variant: NeoButtonVariant.secondary,
                size: NeoButtonSize.sm,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
