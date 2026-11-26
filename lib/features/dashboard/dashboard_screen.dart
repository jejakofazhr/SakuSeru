import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/design_system.dart';
import '../../core/providers/domain_providers.dart';
import '../../core/providers/presentation_providers.dart';
import '../../core/utils/idr_formatter.dart';
import '../../domain/services/dashboard_snapshot_builder.dart';
import 'envelope_grid.dart';
import 'quick_text_bar.dart';

/// Main Bento Home Dashboard (`docs/flows.md` §1 & §3, `docs/design.md` §7).
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neoTheme;
    final snapshotAsync = ref.watch(dashboardSnapshotProvider);
    final displayName =
        ref.watch(appSettingsStreamProvider).value?.displayName ?? 'Sobat Saku';

    return snapshotAsync.when(
      loading: () => const _DashboardLoadingView(),
      error: (_, _) => Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: NeoNotice(
            tone: NeoNoticeTone.error,
            message: 'Gagal membaca database lokal di perangkatmu.',
            actionLabel: 'Muat Ulang Database Lokal',
            onAction: () {
              ref.invalidate(activePeriodStreamProvider);
              ref.invalidate(activeEnvelopesStreamProvider);
              ref.invalidate(appSettingsStreamProvider);
            },
          ),
        ),
      ),
      data: (snapshot) {
        if (snapshot == null) {
          return Center(
            child: NeoEmptyState(
              icon: NeoIconKey.tabungan,
              accentColor: neo.brandPrimary,
              title: 'Gajian udah masuk? Yuk bagi ke amplop!',
              message:
                  'Susun pos pengeluaran bulananmu dalam hitungan detik tanpa perlu akun.',
              actionLabel: 'Mulai Ritual Gajian',
              onAction: () => context.go('/payday-setup'),
            ),
          );
        }
        return _DashboardContentView(
          displayName: displayName,
          snapshot: snapshot,
        );
      },
    );
  }
}

class _DashboardLoadingView extends StatelessWidget {
  const _DashboardLoadingView();

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          NeoSkeleton(width: 160, height: 28),
          SizedBox(height: 16),
          NeoSkeleton(height: 156),
          SizedBox(height: 16),
          NeoSkeleton(height: 50),
          SizedBox(height: 20),
          Row(
            children: <Widget>[
              Expanded(child: NeoSkeleton(height: 132)),
              SizedBox(width: 12),
              Expanded(child: NeoSkeleton(height: 132)),
            ],
          ),
        ],
      ),
    );
  }
}

class _DashboardContentView extends StatelessWidget {
  final String displayName;
  final DashboardSnapshot snapshot;

  const _DashboardContentView({
    required this.displayName,
    required this.snapshot,
  });

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    final firstOverbudget = snapshot.overbudgetEnvelopes.isNotEmpty
        ? snapshot.overbudgetEnvelopes.first
        : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Halo, $displayName!',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NeoTypography.headingLg(color: neo.inkPrimary),
                    ),
                    Text(
                      snapshot.periodLabel,
                      style: NeoTypography.bodyRegular(color: neo.inkSecondary),
                    ),
                  ],
                ),
              ),
              if (snapshot.streak > 0)
                NeoSurface(
                  color: neo.financeSnack,
                  elevation: NeoElevation.sm,
                  borderWidth: neo.borderThin,
                  borderRadius: neo.radiusPill,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      NeoIcon(
                        icon: NeoIconKey.streakFlame,
                        size: 16,
                        color: neo.inkPrimary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${snapshot.streak}',
                        style: NeoTypography.captionBold(color: neo.inkPrimary),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (snapshot.isPeriodOverdue) ...<Widget>[
            const NeoNotice(
              tone: NeoNoticeTone.info,
              message: 'Periode ini sudah melewati tanggal gajian berikutnya.',
            ),
            const SizedBox(height: 12),
          ],
          NeoSafeToSpendCard(
            safeToSpendToday: snapshot.safeToSpendToday,
            daysUntilPayday: snapshot.daysUntilPayday,
            totalFlexibleRemaining: snapshot.totalFlexibleRemaining,
            streakCount: snapshot.streak,
          ),
          if (snapshot.safeToSpendToday == 0 &&
              snapshot.mostStrainedEnvelopeId != null) ...<Widget>[
            const SizedBox(height: 12),
            NeoButton(
              label: 'Atur Ulang Pos',
              variant: NeoButtonVariant.secondary,
              fullWidth: true,
              onPressed: () => context
                  .push('/envelopes/${snapshot.mostStrainedEnvelopeId}'),
            ),
          ],
          if (firstOverbudget != null) ...<Widget>[
            const SizedBox(height: 14),
            NeoNotice(
              tone: NeoNoticeTone.error,
              message:
                  'Ups, pos ${firstOverbudget.envelope.name} kelewatan ${IdrFormatter.format(firstOverbudget.remaining.abs())}. Tenang, bisa ditambal dari pos lain kok.',
              actionLabel: 'Tambal Pos',
              onAction: () =>
                  context.push('/envelopes/${firstOverbudget.envelope.id}'),
            ),
          ],
          const SizedBox(height: 16),
          const QuickTextBar(),
          const SizedBox(height: 20),
          Text(
            'Pos Bulan Ini',
            style: NeoTypography.headingMd(color: neo.inkPrimary),
          ),
          const SizedBox(height: 12),
          EnvelopeGrid(envelopes: snapshot.envelopes),
        ],
      ),
    );
  }
}
