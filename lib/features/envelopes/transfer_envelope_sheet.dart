import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/design_system.dart';
import '../../core/errors/app_exception.dart';
import '../../core/providers/app_toast_provider.dart';
import '../../core/providers/domain_providers.dart';
import '../../core/utils/idr_formatter.dart';
import '../../domain/entities/envelope_entity.dart';

/// Overbudget rescue & inter-envelope transfer bottom sheet (`docs/flows.md` Flow C).
class TransferEnvelopeSheet extends ConsumerStatefulWidget {
  final String toEnvelopeId;
  final int suggestedAmount;
  final String? periodId;
  final List<EnvelopeSummary> envelopes;

  const TransferEnvelopeSheet({
    super.key,
    required this.toEnvelopeId,
    this.suggestedAmount = 0,
    required this.periodId,
    required this.envelopes,
  });

  static Future<void> show(
    BuildContext context,
    WidgetRef ref, {
    required String toEnvelopeId,
    int suggestedAmount = 0,
  }) async {
    final envsStreamed = ref.read(activeEnvelopesStreamProvider);
    List<EnvelopeSummary> envelopes;
    String? periodId;

    if (envsStreamed.hasValue) {
      envelopes = envsStreamed.requireValue;
      for (final item in envelopes) {
        if (item.envelope.id == toEnvelopeId) {
          periodId = item.envelope.periodId;
          break;
        }
      }
      periodId ??=
          envelopes.isNotEmpty ? envelopes.first.envelope.periodId : null;
      if (periodId == null) {
        final periodStreamed = ref.read(activePeriodStreamProvider);
        if (periodStreamed.hasValue) {
          periodId = periodStreamed.value?.id;
        }
      }
    } else {
      final periodStreamed = ref.read(activePeriodStreamProvider);
      final period = periodStreamed.hasValue
          ? periodStreamed.value
          : await ref.read(periodRepositoryProvider).getActivePeriod();
      periodId = period?.id;
      envelopes = period != null
          ? await ref
              .read(envelopeRepositoryProvider)
              .getSummariesByPeriod(period.id)
          : const <EnvelopeSummary>[];
    }

    if (!context.mounted) return;
    await showNeoBottomSheet<void>(
      context: context,
      builder: (_) => TransferEnvelopeSheet(
        toEnvelopeId: toEnvelopeId,
        suggestedAmount: suggestedAmount,
        periodId: periodId,
        envelopes: envelopes,
      ),
    );
  }

  @override
  ConsumerState<TransferEnvelopeSheet> createState() =>
      _TransferEnvelopeSheetState();
}

class _TransferEnvelopeSheetState extends ConsumerState<TransferEnvelopeSheet> {
  late final NeoNumpadController _numpadController;
  late int _amount;
  String? _selectedFromId;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _amount = widget.suggestedAmount < 0 ? 0 : widget.suggestedAmount;
    _numpadController = NeoNumpadController(_amount);
    _numpadController.addListener(_handleNumpadChanged);
  }

  void _handleNumpadChanged() {
    setState(() {
      _amount = _numpadController.value;
      _errorMessage = null;
    });
  }

  @override
  void dispose() {
    _numpadController.removeListener(_handleNumpadChanged);
    _numpadController.dispose();
    super.dispose();
  }

  Future<void> _handleTransfer(EnvelopeSummary fromSummary) async {
    if (_isSubmitting || widget.periodId == null) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await ref.read(transferEnvelopeUseCaseProvider).execute(
            periodId: widget.periodId!,
            fromEnvelopeId: fromSummary.envelope.id,
            toEnvelopeId: widget.toEnvelopeId,
            amount: _amount,
          );

      String toName = 'Pos';
      for (final item in widget.envelopes) {
        if (item.envelope.id == widget.toEnvelopeId) {
          toName = item.envelope.name;
          break;
        }
      }

      ref.read(appToastProvider.notifier).showInfo(
            '${IdrFormatter.format(_amount)} dipindahkan dari ${fromSummary.envelope.name} ke $toName',
          );

      if (mounted) {
        Navigator.of(context).pop();
      }
    } on AppException catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _errorMessage = e.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _errorMessage = 'Gagal memindahkan saldo antar pos.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    final sources = widget.envelopes
        .where(
          (e) => e.envelope.id != widget.toEnvelopeId && e.remaining > 0,
        )
        .toList();

    if (sources.isEmpty) {
      return NeoSheetFrame(
        title: 'Pinjam dari Pos Lain',
        child: NeoEmptyState(
          icon: NeoIconKey.transferEnvelope,
          accentColor: neo.surfaceMuted,
          title: 'Tidak Ada Pos Surplus',
          message: 'Belum ada pos dengan sisa saldo untuk dipinjam.',
        ),
      );
    }

    EnvelopeSummary? selectedSource;
    for (final s in sources) {
      if (s.envelope.id == _selectedFromId) {
        selectedSource = s;
        break;
      }
    }

    final canSubmit = selectedSource != null &&
        !_isSubmitting &&
        widget.periodId != null &&
        _amount > 0 &&
        _amount <= selectedSource.remaining;

    return NeoSheetFrame(
      title: 'Pinjam dari Pos Lain',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (_errorMessage != null) ...<Widget>[
            NeoNotice(
              tone: NeoNoticeTone.error,
              message: _errorMessage!,
            ),
            const SizedBox(height: 12),
          ],
          Text(
            'Pilih Pos Sumber (Surplus)',
            style: NeoTypography.labelSm(color: neo.inkPrimary),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                for (int i = 0; i < sources.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(width: 8),
                  _SourceEnvelopeChip(
                    summary: sources[i],
                    selected: sources[i].envelope.id == _selectedFromId,
                    onTap: () => setState(() {
                      _selectedFromId = sources[i].envelope.id;
                      _errorMessage = null;
                    }),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          NeoSurface(
            width: double.infinity,
            color: neo.surfaceMuted,
            elevation: NeoElevation.none,
            borderRadius: neo.radiusMd,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: NeoCurrencyText(
                amount: _amount,
                scale: NeoCurrencyScale.hero,
                color: neo.inkPrimary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          NeoNumpad(controller: _numpadController),
          const SizedBox(height: 14),
          NeoButton(
            label: 'PINDAHKAN SALDO',
            size: NeoButtonSize.lg,
            fullWidth: true,
            onPressed: canSubmit ? () => _handleTransfer(selectedSource!) : null,
          ),
        ],
      ),
    );
  }
}

class _SourceEnvelopeChip extends StatelessWidget {
  final EnvelopeSummary summary;
  final bool selected;
  final VoidCallback onTap;

  const _SourceEnvelopeChip({
    required this.summary,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    final accent = neo.accentForToken(summary.envelope.colorToken);

    return NeoPressable(
      onTap: onTap,
      semanticLabel: summary.envelope.name,
      color: selected ? accent : neo.surfaceCard,
      elevation: selected ? NeoElevation.sm : NeoElevation.none,
      borderWidth: neo.borderThin,
      borderRadius: neo.radiusMd,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          NeoIcon(
            icon: NeoIconKey.fromStorageKey(summary.envelope.iconKey),
            size: 16,
            color: neo.inkPrimary,
          ),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                summary.envelope.name,
                style: NeoTypography.labelSm(color: neo.inkPrimary),
              ),
              NeoCurrencyText(
                amount: summary.remaining,
                scale: NeoCurrencyScale.compact,
                color: neo.inkPrimary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
