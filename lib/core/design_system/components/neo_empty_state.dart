import 'package:flutter/widgets.dart';

import '../icons/neo_icon_key.dart';
import '../theme/neo_theme_extension.dart';
import '../tokens/neo_typography.dart';
import 'neo_button.dart';
import 'neo_icon_badge.dart';

/// Anti-blank-screen empty state (`docs/flows.md` §3).
class NeoEmptyState extends StatelessWidget {
  final NeoIconKey icon;
  final Color accentColor;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const NeoEmptyState({
    super.key,
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          NeoIconBadge(icon: icon, backgroundColor: accentColor, size: 56),
          const SizedBox(height: 18),
          Text(
            title,
            textAlign: TextAlign.center,
            style: NeoTypography.headingMd(color: neo.inkPrimary),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: NeoTypography.bodyRegular(color: neo.inkSecondary),
          ),
          if (actionLabel != null) ...<Widget>[
            const SizedBox(height: 18),
            NeoButton(label: actionLabel!, onPressed: onAction),
          ],
        ],
      ),
    );
  }
}
