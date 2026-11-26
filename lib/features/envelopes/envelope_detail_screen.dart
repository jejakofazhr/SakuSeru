import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/design_system.dart';
import '../../core/providers/presentation_providers.dart';
import '../../core/utils/idr_formatter.dart';
import '../../domain/entities/envelope_entity.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/services/budget_calculator.dart';
import 'transfer_envelope_sheet.dart';

/// Detailed envelope view with ledger breakdown and overbudget rescue (`docs/flows.md` Flow C).
class EnvelopeDetailScreen extends ConsumerWidget {
  final String envelopeId;

  const EnvelopeDetailScreen({super.key, required this.envelopeId});

  void _navigateBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neoTheme;
    final summaryAsync = ref.watch(envelopeSummaryProvider(envelopeId));

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Row(
                children: <Widget>[
                  NeoPressable(
                    onTap: () => _navigateBack(context),
                    semanticLabel: 'Kembali',
                    width: 48,
                    height: 48,
                    color: neo.surfaceCard,
                    elevation: NeoElevation.sm,
                    borderRadius: neo.radiusMd,
                    child: Center(
                      child: NeoIcon(
                        icon: NeoIconKey.back,
                        size: 20,
                        color: neo.inkPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Detail Pos',
                      style: NeoTypography.headingLg(color: neo.inkPrimary),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: summaryAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    children: <Widget>[
                      NeoSkeleton(height: 140),
                      SizedBox(height: 14),
                      NeoSkeleton(height: 110),
                    ],
                  ),
                ),
                error: (_, _) => const Padding(
                  padding: EdgeInsets.all(20),
                  child: NeoNotice(
                    tone: NeoNoticeTone.error,
                    message: 'Gagal memuat detail pos anggaran.',
                  ),
                ),
                data: (summary) {
                  if (summary == null) {
                    return Center(
                      child: NeoEmptyState(
                        icon: NeoIconKey.makan,
                        accentColor: neo.surfaceMuted,
                        title: 'Pos Tidak Ditemukan',
                        message:
                            'Pos anggaran ini tidak ditemukan pada periode aktif.',
                        actionLabel: 'Kembali',
                        onAction: () => _navigateBack(context),
                      ),
                    );
                  }
                  return _EnvelopeDetailBody(summary: summary);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EnvelopeDetailBody extends ConsumerWidget {
  final EnvelopeSummary summary;

  const _EnvelopeDetailBody({required this.summary});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neoTheme;
    final env = summary.envelope;
    final accent = neo.accentForToken(env.colorToken);
    final txsAsync = ref.watch(envelopeTransactionsProvider(env.id));
    final isOverbudget = summary.health == EnvelopeHealth.overbudget;
    final deficit = summary.remaining < 0 ? summary.remaining.abs() : 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          NeoFolderCard(
            name: env.name,
            icon: NeoIconKey.fromStorageKey(env.iconKey),
            accentColor: accent,
            allocated: env.allocatedAmount,
            rolloverIn: env.rolloverInAmount,
            totalSpent: summary.totalSpent,
          ),
          if (isOverbudget) ...<Widget>[
            const SizedBox(height: 14),
            NeoNotice(
              tone: NeoNoticeTone.error,
              message:
                  'Ups, pos ${env.name} kelewatan ${IdrFormatter.format(deficit)}. Tenang, bisa ditambal dari pos lain kok.',
              actionLabel: 'Tambal Pos',
              onAction: () => TransferEnvelopeSheet.show(
                context,
                ref,
                toEnvelopeId: env.id,
                suggestedAmount: deficit,
              ),
            ),
          ],
          const SizedBox(height: 14),
          NeoSurface(
            width: double.infinity,
            color: neo.surfaceCard,
            elevation: NeoElevation.sm,
            borderRadius: neo.radiusMd,
            padding: const EdgeInsets.all(14),
            child: Column(
              children: <Widget>[
                _StatRow(
                  label: 'Alokasi',
                  amount: env.allocatedAmount,
                ),
                const SizedBox(height: 8),
                _StatRow(
                  label: 'Pinjaman antar pos',
                  amount: env.rolloverInAmount,
                  showPlusSign: true,
                ),
                const SizedBox(height: 8),
                _StatRow(
                  label: 'Terpakai',
                  amount: summary.totalSpent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          NeoButton(
            label: 'Pinjam dari Pos Lain',
            variant: NeoButtonVariant.secondary,
            fullWidth: true,
            leadingIcon: NeoIconKey.transferEnvelope,
            onPressed: () => TransferEnvelopeSheet.show(
              context,
              ref,
              toEnvelopeId: env.id,
              suggestedAmount: deficit,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Riwayat Pos',
            style: NeoTypography.headingMd(color: neo.inkPrimary),
          ),
          const SizedBox(height: 10),
          txsAsync.when(
            loading: () => const NeoSkeleton(height: 80),
            error: (_, _) => const NeoNotice(
              tone: NeoNoticeTone.error,
              message: 'Gagal memuat riwayat transaksi pos.',
            ),
            data: (transactions) {
              if (transactions.isEmpty) {
                return NeoEmptyState(
                  icon: NeoIconKey.rekap,
                  accentColor: neo.surfaceMuted,
                  title: 'Belum Ada Transaksi',
                  message: 'Belum ada transaksi di pos ini.',
                );
              }
              return Column(
                children: <Widget>[
                  for (int i = 0; i < transactions.length; i++) ...<Widget>[
                    if (i > 0) const SizedBox(height: 8),
                    _EnvelopeTransactionRow(
                      envelope: env,
                      accentColor: accent,
                      item: transactions[i],
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final int amount;
  final bool showPlusSign;

  const _StatRow({
    required this.label,
    required this.amount,
    this.showPlusSign = false,
  });

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: NeoTypography.bodyRegular(color: neo.inkSecondary),
          ),
        ),
        const SizedBox(width: 8),
        NeoCurrencyText(
          amount: amount,
          scale: NeoCurrencyScale.row,
          showPlusSign: showPlusSign,
          color: neo.inkPrimary,
        ),
      ],
    );
  }
}

class _EnvelopeTransactionRow extends StatelessWidget {
  final EnvelopeEntity envelope;
  final Color accentColor;
  final TransactionWithSplits item;

  const _EnvelopeTransactionRow({
    required this.envelope,
    required this.accentColor,
    required this.item,
  });

  static String _sourceLabel(InputSource source) => switch (source) {
        InputSource.scanReceipt => 'Scan Struk',
        InputSource.qrisScreenshot => 'QRIS',
        InputSource.quickText => 'Ketik Cepat',
        InputSource.manual => 'Manual',
      };

  static String _formatHm(DateTime dt) {
    final local = dt.toLocal();
    final h = local.hour.toString().padLeft(2, '0');
    final m = local.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    final tx = item.transaction;
    final isTransfer = tx.txType == TransactionType.envelopeTransfer;

    final displayAmount = item.amountForEnvelope(envelope.id);

    return NeoSurface(
      width: double.infinity,
      color: neo.surfaceCard,
      elevation: NeoElevation.sm,
      borderRadius: neo.radiusMd,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: <Widget>[
          NeoIconBadge(
            icon: isTransfer
                ? NeoIconKey.transferEnvelope
                : NeoIconKey.fromStorageKey(envelope.iconKey),
            backgroundColor: isTransfer ? neo.brandPrimary : accentColor,
            size: 36,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  tx.merchantName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NeoTypography.titleSm(color: neo.inkPrimary),
                ),
                Text(
                  '${isTransfer ? 'Transfer Pos' : _sourceLabel(tx.inputSource)} · ${_formatHm(tx.occurredAt)}',
                  style: NeoTypography.labelSm(color: neo.inkSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          NeoCurrencyText(
            amount: isTransfer ? displayAmount : -displayAmount,
            scale: NeoCurrencyScale.row,
            showPlusSign: isTransfer,
            color: isTransfer ? neo.financeSafe : neo.inkPrimary,
          ),
        ],
      ),
    );
  }
}
