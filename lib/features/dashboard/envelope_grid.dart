import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/design_system.dart';
import '../../domain/entities/envelope_entity.dart';

/// Two-column responsive grid of [NeoFolderCard] envelopes (`docs/design.md` §7).
class EnvelopeGrid extends StatelessWidget {
  final List<EnvelopeSummary> envelopes;

  const EnvelopeGrid({super.key, required this.envelopes});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 0; i < envelopes.length; i += 2) ...<Widget>[
          if (i > 0) const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(child: _buildCard(context, envelopes[i])),
              const SizedBox(width: 12),
              Expanded(
                child: i + 1 < envelopes.length
                    ? _buildCard(context, envelopes[i + 1])
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildCard(BuildContext context, EnvelopeSummary summary) {
    final neo = context.neoTheme;
    final env = summary.envelope;
    return NeoFolderCard(
      name: env.name,
      icon: NeoIconKey.fromStorageKey(env.iconKey),
      accentColor: neo.accentForToken(env.colorToken),
      allocated: env.allocatedAmount,
      rolloverIn: env.rolloverInAmount,
      totalSpent: summary.totalSpent,
      onTap: () => context.push('/envelopes/${env.id}'),
    );
  }
}
