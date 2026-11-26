import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/design_system.dart';
import '../../core/providers/app_toast_provider.dart';
import '../../core/providers/domain_providers.dart';
import '../../core/utils/idr_formatter.dart';
import '../../domain/entities/envelope_entity.dart';
import '../../domain/entities/transaction_draft.dart';
import '../../domain/entities/transaction_entity.dart';
import 'transaction_entry_controller.dart';

/// Unified confirmation & manual entry bottom sheet (`docs/flows.md` Flow B).
class TransactionEntrySheet extends ConsumerStatefulWidget {
  final TransactionDraft? initialDraft;

  const TransactionEntrySheet({super.key, this.initialDraft});

  static Future<bool> show(
    BuildContext context,
    WidgetRef ref, {
    TransactionDraft? draft,
  }) async {
    final sub = ref.listenManual(transactionEntryControllerProvider, (_, _) {});
    try {
      final notifier = ref.read(transactionEntryControllerProvider.notifier);
      if (draft != null) {
        notifier.beginFromDraft(draft);
      } else {
        await notifier.beginManual();
      }
      if (!context.mounted) return false;
      final saved = await showNeoBottomSheet<bool>(
        context: context,
        builder: (_) => TransactionEntrySheet(initialDraft: draft),
      );
      return saved ?? false;
    } finally {
      sub.close();
    }
  }

  @override
  ConsumerState<TransactionEntrySheet> createState() =>
      _TransactionEntrySheetState();
}

class _TransactionEntrySheetState extends ConsumerState<TransactionEntrySheet> {
  late final TextEditingController _merchantController;
  late final NeoNumpadController _numpadController;
  late bool _showNumpad;

  @override
  void initState() {
    super.initState();
    final draft = widget.initialDraft;
    _showNumpad = draft == null;
    _merchantController = TextEditingController(text: draft?.merchantName ?? '');
    _numpadController = NeoNumpadController(draft?.totalAmount ?? 0);
    _numpadController.addListener(_handleNumpadChanged);
  }

  void _handleNumpadChanged() {
    ref
        .read(transactionEntryControllerProvider.notifier)
        .setAmount(_numpadController.value);
  }

  @override
  void dispose() {
    _numpadController.removeListener(_handleNumpadChanged);
    _numpadController.dispose();
    _merchantController.dispose();
    super.dispose();
  }

  Future<void> _handleSave(List<EnvelopeSummary> envelopes) async {
    final notifier = ref.read(transactionEntryControllerProvider.notifier);
    final beforeSave = ref.read(transactionEntryControllerProvider);
    final txId = await notifier.save();
    if (txId == null || !mounted) return;

    String envName = 'Pos';
    for (final s in envelopes) {
      if (s.envelope.id == beforeSave.envelopeId) {
        envName = s.envelope.name;
        break;
      }
    }

    ref.read(appToastProvider.notifier).showUndoable(
          message: '${IdrFormatter.format(beforeSave.amount)} dipotong dari $envName',
          transactionId: txId,
        );

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    final state = ref.watch(transactionEntryControllerProvider);
    final notifier = ref.read(transactionEntryControllerProvider.notifier);
    final envelopesAsync = ref.watch(activeEnvelopesStreamProvider);
    final envelopes = envelopesAsync.value ?? const <EnvelopeSummary>[];

    final isOcrSource = state.source == InputSource.scanReceipt ||
        state.source == InputSource.qrisScreenshot;
    final showLowConfidenceWarning =
        isOcrSource && state.confidence >= 0.60 && state.confidence < 0.85;

    return NeoSheetFrame(
      title: widget.initialDraft == null
          ? 'Catat Pengeluaran'
          : 'Konfirmasi Transaksi',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (showLowConfidenceWarning) ...<Widget>[
            const NeoNotice(
              tone: NeoNoticeTone.warning,
              message: 'Cek angkanya ya, struk agak kurang jelas',
            ),
            const SizedBox(height: 12),
          ],
          if (state.errorMessage != null) ...<Widget>[
            NeoNotice(
              tone: NeoNoticeTone.error,
              message: state.errorMessage!,
            ),
            const SizedBox(height: 12),
          ],
          NeoInputShell(
            controller: _merchantController,
            hintText: 'Nama toko / keterangan (opsional)',
            onChanged: notifier.setMerchant,
          ),
          const SizedBox(height: 12),
          NeoSurface(
            width: double.infinity,
            color: neo.surfaceMuted,
            borderColor:
                state.amount == 0 ? neo.financeOverbudget : neo.inkPrimary,
            elevation: NeoElevation.none,
            borderRadius: neo.radiusMd,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: NeoCurrencyText(
                          amount: state.amount,
                          scale: NeoCurrencyScale.hero,
                          color: neo.inkPrimary,
                        ),
                      ),
                      if (state.amount == 0) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(
                          'Nominal harus lebih dari Rp 0',
                          style: NeoTypography.labelSm(
                            color: neo.financeOverbudget,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (!_showNumpad)
                  NeoButton(
                    label: 'Edit',
                    size: NeoButtonSize.sm,
                    variant: NeoButtonVariant.secondary,
                    onPressed: () => setState(() => _showNumpad = true),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Masuk ke Pos (1-Tap)',
            style: NeoTypography.labelSm(color: neo.inkPrimary),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                for (int i = 0; i < envelopes.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(width: 8),
                  NeoPillChip(
                    label: envelopes[i].envelope.name,
                    leadingIcon: NeoIconKey.fromStorageKey(
                      envelopes[i].envelope.iconKey,
                    ),
                    selectedColor: neo.accentForToken(
                      envelopes[i].envelope.colorToken,
                    ),
                    selected: envelopes[i].envelope.id == state.envelopeId,
                    showAiSparkle:
                        envelopes[i].envelope.id == state.envelopeId &&
                            !state.didUserConfirmCategory &&
                            state.matchTier != null &&
                            state.matchTier != CategoryMatchTier.userMemory,
                    onTap: () =>
                        notifier.selectEnvelope(envelopes[i].envelope.id),
                  ),
                ],
              ],
            ),
          ),
          if (_showNumpad) ...<Widget>[
            const SizedBox(height: 12),
            NeoNumpad(controller: _numpadController),
          ],
          const SizedBox(height: 14),
          NeoButton(
            label: 'SIMPAN & POTONG POS',
            size: NeoButtonSize.lg,
            fullWidth: true,
            onPressed:
                (state.amount > 0 && !state.isSaving && envelopes.isNotEmpty)
                    ? () => _handleSave(envelopes)
                    : null,
          ),
        ],
      ),
    );
  }
}
