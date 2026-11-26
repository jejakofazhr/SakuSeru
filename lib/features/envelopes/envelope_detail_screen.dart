import 'package:material_ui/material_ui.dart';

import '../../core/design_system/design_system.dart';

/// Task 3 stub; replaced by the full envelope detail & rescue view in Task 7.
class EnvelopeDetailScreen extends StatelessWidget {
  final String envelopeId;

  const EnvelopeDetailScreen({super.key, required this.envelopeId});

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: NeoEmptyState(
            icon: NeoIconKey.makan,
            accentColor: neo.financeFood,
            title: 'EnvelopeDetailScreen',
            message: envelopeId,
          ),
        ),
      ),
    );
  }
}
