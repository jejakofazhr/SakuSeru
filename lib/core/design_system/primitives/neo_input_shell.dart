import 'package:material_ui/material_ui.dart';

import '../theme/neo_theme_extension.dart';
import '../tokens/neo_spacing.dart';
import '../tokens/neo_typography.dart';
import 'neo_surface.dart';

/// Core NeoBut text input wrapper (`docs/design.md` §4.C).
///
/// Reuses [NeoSurface] directly:
/// - Unfocused: `inkPrimary` border & hard shadow
/// - Focused (no error): `brandPrimary` hard shadow
/// - Error (`errorText != null`): `financeOverbudget` border, hard shadow & caption
class NeoInputShell extends StatefulWidget {
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hintText;
  final String? labelText;
  final String? errorText;
  final Widget? leading;
  final Widget? trailing;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool readOnly;
  final VoidCallback? onTap;

  const NeoInputShell({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText,
    this.labelText,
    this.errorText,
    this.leading,
    this.trailing,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.readOnly = false,
    this.onTap,
  });

  @override
  State<NeoInputShell> createState() => _NeoInputShellState();
}

class _NeoInputShellState extends State<NeoInputShell> {
  FocusNode? _internalFocusNode;
  bool _isFocused = false;

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _effectiveFocusNode.addListener(_handleFocusChange);
    _isFocused = _effectiveFocusNode.hasFocus;
  }

  @override
  void didUpdateWidget(covariant NeoInputShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _internalFocusNode)?.removeListener(_handleFocusChange);
      if (widget.focusNode != null && _internalFocusNode != null) {
        _internalFocusNode!.dispose();
        _internalFocusNode = null;
      }
      _effectiveFocusNode.addListener(_handleFocusChange);
      _isFocused = _effectiveFocusNode.hasFocus;
    }
  }

  void _handleFocusChange() {
    final focused = _effectiveFocusNode.hasFocus;
    if (_isFocused != focused && mounted) {
      setState(() => _isFocused = focused);
    }
  }

  @override
  void dispose() {
    (widget.focusNode ?? _internalFocusNode)?.removeListener(_handleFocusChange);
    _internalFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;

    final resolvedBorderColor = hasError ? neo.financeOverbudget : neo.inkPrimary;
    final resolvedShadowColor = hasError
        ? neo.financeOverbudget
        : (_isFocused ? neo.brandPrimary : neo.inkPrimary);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (widget.labelText != null) ...<Widget>[
          Text(
            widget.labelText!,
            style: NeoTypography.labelSm(color: neo.inkPrimary),
          ),
          const SizedBox(height: 6),
        ],
        NeoSurface(
          color: neo.surfaceCard,
          elevation: NeoElevation.md,
          borderRadius: neo.radiusMd,
          borderColor: resolvedBorderColor,
          shadowColor: resolvedShadowColor,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: NeoSpacing.minTouchTarget - 4),
            child: Row(
              children: <Widget>[
                if (widget.leading != null) ...<Widget>[
                  widget.leading!,
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _effectiveFocusNode,
                    keyboardType: widget.keyboardType,
                    textInputAction: widget.textInputAction,
                    onChanged: widget.onChanged,
                    onSubmitted: widget.onSubmitted,
                    readOnly: widget.readOnly,
                    onTap: widget.onTap,
                    style: NeoTypography.bodyMd(color: neo.inkPrimary),
                    cursorColor: neo.inkPrimary,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      isCollapsed: false,
                      hintText: widget.hintText,
                      hintStyle: NeoTypography.bodyRegular(color: neo.inkSecondary),
                    ),
                  ),
                ),
                if (widget.trailing != null) ...<Widget>[
                  const SizedBox(width: 10),
                  widget.trailing!,
                ],
              ],
            ),
          ),
        ),
        if (hasError) ...<Widget>[
          const SizedBox(height: 6),
          Text(
            widget.errorText!,
            style: NeoTypography.labelSm(color: neo.financeOverbudget),
          ),
        ],
      ],
    );
  }
}
