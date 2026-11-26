import 'package:material_ui/material_ui.dart';

import '../primitives/neo_surface.dart';
import '../theme/neo_theme_extension.dart';
import '../tokens/neo_colors.dart';
import '../tokens/neo_typography.dart';

/// Opens a NeoBut bottom sheet; the content supplies its own [NeoSheetFrame].
Future<T?> showNeoBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  final neo = context.neoTheme;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: NeoColors.transparent,
    elevation: 0,
    barrierColor: neo.inkPrimary.withValues(alpha: 0.45),
    builder: builder,
  );
}

/// Rounded-top heavy-border frame with drag handle, optional title, and keyboard inset padding.
class NeoSheetFrame extends StatelessWidget {
  final Widget child;
  final String? title;

  const NeoSheetFrame({super.key, required this.child, this.title});

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: NeoSurface(
        width: double.infinity,
        color: neo.surfaceCard,
        elevation: NeoElevation.none,
        borderWidth: neo.borderHeavy,
        customBorderRadius: BorderRadius.vertical(top: Radius.circular(neo.radiusLg)),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: NeoSurface(
                  width: 44,
                  height: 6,
                  color: neo.surfaceMuted,
                  elevation: NeoElevation.none,
                  borderWidth: neo.borderThin,
                  borderRadius: neo.radiusPill,
                  child: const SizedBox.shrink(),
                ),
              ),
              if (title != null) ...<Widget>[
                const SizedBox(height: 14),
                Text(title!, style: NeoTypography.headingMd(color: neo.inkPrimary)),
              ],
              const SizedBox(height: 14),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
