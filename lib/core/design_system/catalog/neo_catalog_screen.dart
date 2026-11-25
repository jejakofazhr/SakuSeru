import 'package:material_ui/material_ui.dart';

import '../../../domain/services/budget_calculator.dart';
import '../components/neo_button.dart';
import '../components/neo_currency_text.dart';
import '../components/neo_folder_card.dart';
import '../components/neo_numpad.dart';
import '../components/neo_pill_chip.dart';
import '../components/neo_safe_to_spend_card.dart';
import '../components/neo_scan_fab.dart';
import '../components/neo_toast.dart';
import '../icons/neo_icon.dart';
import '../icons/neo_icon_key.dart';
import '../primitives/neo_input_shell.dart';
import '../primitives/neo_surface.dart';
import '../theme/neo_theme_extension.dart';
import '../tokens/neo_spacing.dart';
import '../tokens/neo_typography.dart';

/// Interactive Design System Catalog verifying all Milestone 1 NeoBut primitives & finance widgets.
class NeoCatalogScreen extends StatefulWidget {
  const NeoCatalogScreen({super.key});

  @override
  State<NeoCatalogScreen> createState() => _NeoCatalogScreenState();
}

class _NeoCatalogScreenState extends State<NeoCatalogScreen> {
  late final NeoNumpadController _numpadController;
  late final TextEditingController _quickInputController;

  String _selectedChip = 'Jajan';
  bool _showInputError = false;
  bool _zeroSafeToSpendDemo = false;
  String? _toastMessage;
  int _lastSavedAmount = 0;

  static const List<EnvelopeBalanceSnapshot> _demoSnapshots = <EnvelopeBalanceSnapshot>[
    EnvelopeBalanceSnapshot(
      id: 'makan',
      allocated: 1200000,
      rolloverIn: 60000,
      totalSpent: 440000,
      includeInSafeToSpend: true,
    ),
    EnvelopeBalanceSnapshot(
      id: 'jajan',
      allocated: 400000,
      rolloverIn: 0,
      totalSpent: 320000,
      includeInSafeToSpend: true,
    ),
    EnvelopeBalanceSnapshot(
      id: 'reward',
      allocated: 150000,
      rolloverIn: 0,
      totalSpent: 180000,
      includeInSafeToSpend: true,
    ),
    EnvelopeBalanceSnapshot(
      id: 'tabungan',
      allocated: 1500000,
      rolloverIn: 0,
      totalSpent: 0,
      includeInSafeToSpend: false,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _numpadController = NeoNumpadController(0);
    _quickInputController = TextEditingController();
  }

  @override
  void dispose() {
    _numpadController.dispose();
    _quickInputController.dispose();
    super.dispose();
  }

  void _showToast(String message) {
    setState(() {
      _toastMessage = message;
    });
  }

  void _saveDemoAmount() {
    final current = _numpadController.value;
    setState(() {
      _lastSavedAmount = current;
      _toastMessage = 'Tersimpan ke Pos $_selectedChip';
    });
    _numpadController.clear();
  }

  void _undoDemoSave() {
    setState(() {
      _numpadController.value = _lastSavedAmount;
      _toastMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    final computedSafeToSpend = _zeroSafeToSpendDemo
        ? 0
        : BudgetCalculator.calculateSafeToSpendToday(
            flexibleEnvelopes: _demoSnapshots,
            today: DateTime(2026, 11, 26),
            periodEndDate: DateTime(2026, 12, 7),
          );

    return Scaffold(
      backgroundColor: neo.surfaceCanvas,
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            ListView(
              padding: const EdgeInsets.fromLTRB(
                NeoSpacing.xl,
                NeoSpacing.lg,
                NeoSpacing.xl,
                96,
              ),
              children: <Widget>[
                _buildHeader(neo),
                const SizedBox(height: NeoSpacing.xxl),
                _buildSectionTitle(neo, '1. Palette & Elevation'),
                const SizedBox(height: NeoSpacing.md),
                _buildPaletteAndElevation(neo),
                const SizedBox(height: NeoSpacing.xxl),
                _buildSectionTitle(neo, '2. Currency Typography'),
                const SizedBox(height: NeoSpacing.md),
                _buildCurrencyScaleCard(neo),
                const SizedBox(height: NeoSpacing.xxl),
                _buildSectionTitle(neo, '3. Buttons & Scan FAB'),
                const SizedBox(height: NeoSpacing.md),
                _buildButtonsAndFab(neo),
                const SizedBox(height: NeoSpacing.xxl),
                _buildSectionTitle(
                  neo,
                  '4. Safe-to-Spend & Folder Envelopes (Safe / Warning / JEBOL)',
                ),
                const SizedBox(height: NeoSpacing.md),
                NeoSafeToSpendCard(
                  safeToSpendToday: computedSafeToSpend,
                  daysUntilPayday: 12,
                  totalFlexibleRemaining: _zeroSafeToSpendDemo ? 0 : 870000,
                  streakCount: 7,
                ),
                const SizedBox(height: NeoSpacing.sm),
                Align(
                  alignment: Alignment.centerLeft,
                  child: NeoPillChip(
                    label: _zeroSafeToSpendDemo
                        ? 'Mode Rehat Aktif (Tap untuk Normal)'
                        : 'Simulasi Sisa Harian Rp 0',
                    selected: _zeroSafeToSpendDemo,
                    selectedColor: neo.financeReward,
                    onTap: () => setState(() => _zeroSafeToSpendDemo = !_zeroSafeToSpendDemo),
                  ),
                ),
                const SizedBox(height: NeoSpacing.lg),
                _buildEnvelopeGrid(neo),
                const SizedBox(height: NeoSpacing.xxl),
                _buildSectionTitle(neo, '5. Inputs & Pill Chips'),
                const SizedBox(height: NeoSpacing.md),
                _buildInputsAndChips(neo),
                const SizedBox(height: NeoSpacing.xxl),
                _buildSectionTitle(neo, '6. Live Mechanical NeoNumpad & NeoToast'),
                const SizedBox(height: NeoSpacing.md),
                _buildNumpadShowcase(neo),
              ],
            ),
            if (_toastMessage != null)
              Positioned(
                left: NeoSpacing.xl,
                right: NeoSpacing.xl,
                bottom: NeoSpacing.lg,
                child: NeoToast(
                  key: ValueKey<String>(_toastMessage!),
                  message: _toastMessage!,
                  onUndo: _undoDemoSave,
                  onDismissed: () {
                    if (mounted) {
                      setState(() => _toastMessage = null);
                    }
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(NeoTheme neo) {
    return NeoSurface(
      color: neo.brandPrimary,
      borderWidth: neo.borderHeavy,
      borderRadius: neo.radiusLg,
      elevation: NeoElevation.md,
      padding: const EdgeInsets.all(NeoSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'SAKUSERU NEOBUT CATALOG',
            style: NeoTypography.captionBold(color: neo.inkPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            '100% Custom Tactile Primitives',
            style: NeoTypography.headingLg(color: neo.inkPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            ' Seluruh komponen offline SakuSeru dibangun dari NeoSurface, NeoPressable, dan NeoInputShell.',
            style: NeoTypography.bodyMd(color: neo.inkPrimary),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(NeoTheme neo, String title) {
    return Text(
      title,
      style: NeoTypography.headingMd(color: neo.inkPrimary),
    );
  }

  Widget _buildPaletteAndElevation(NeoTheme neo) {
    final swatches = <(String, Color)>[
      ('Sun', neo.brandPrimary),
      ('Safe', neo.financeSafe),
      ('Warn', neo.financeWarning),
      ('Jebol', neo.financeOverbudget),
      ('Reward', neo.financeReward),
      ('Save', neo.financeSavings),
      ('BBM', neo.financeTransport),
      ('Food', neo.financeFood),
      ('Snack', neo.financeSnack),
      ('AI', neo.financeAiGlow),
    ];

    final elevations = <(String, NeoElevation)>[
      ('none', NeoElevation.none),
      ('sm (2,2)', NeoElevation.sm),
      ('md (4,4)', NeoElevation.md),
      ('lg (6,6)', NeoElevation.lg),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final (name, color) in swatches)
              NeoSurface(
                width: 62,
                color: color,
                elevation: NeoElevation.sm,
                borderWidth: neo.borderThin,
                borderRadius: neo.radiusSm,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                child: Center(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: NeoTypography.captionBold(color: neo.inkPrimary),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: NeoSpacing.md),
        Row(
          children: <Widget>[
            for (int i = 0; i < elevations.length; i++) ...<Widget>[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: NeoSurface(
                  color: neo.surfaceCard,
                  elevation: elevations[i].$2,
                  borderRadius: neo.radiusSm,
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                  child: Center(
                    child: Text(
                      elevations[i].$1,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NeoTypography.captionBold(color: neo.inkPrimary),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildCurrencyScaleCard(NeoTheme neo) {
    return NeoSurface(
      width: double.infinity,
      color: neo.surfaceCard,
      elevation: NeoElevation.md,
      borderRadius: neo.radiusMd,
      padding: const EdgeInsets.all(NeoSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const NeoCurrencyText(amount: 72500, scale: NeoCurrencyScale.hero),
          const SizedBox(height: 8),
          const NeoCurrencyText(amount: 1500000, scale: NeoCurrencyScale.card),
          const SizedBox(height: 8),
          NeoCurrencyText(
            amount: 60000,
            scale: NeoCurrencyScale.row,
            color: neo.financeSafe,
            showPlusSign: true,
          ),
          const SizedBox(height: 8),
          NeoCurrencyText(
            amount: -30000,
            scale: NeoCurrencyScale.card,
            color: neo.financeOverbudget,
          ),
        ],
      ),
    );
  }

  Widget _buildButtonsAndFab(NeoTheme neo) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            NeoButton(
              label: 'Primary CTA',
              leadingIcon: NeoIconKey.bolt,
              onPressed: () => _showToast('Primary CTA ditekan'),
            ),
            NeoButton(
              label: 'Secondary',
              variant: NeoButtonVariant.secondary,
              onPressed: () => _showToast('Secondary ditekan'),
            ),
            NeoButton(
              label: 'Klaim Reward',
              variant: NeoButtonVariant.reward,
              size: NeoButtonSize.sm,
              leadingIcon: NeoIconKey.selfReward,
              onPressed: () => _showToast('Reward ditekan'),
            ),
            NeoButton(
              label: 'Hapus',
              variant: NeoButtonVariant.danger,
              size: NeoButtonSize.sm,
              onPressed: () => _showToast('Aksi hapus ditekan'),
            ),
            const NeoButton(
              label: 'Nonaktif',
              size: NeoButtonSize.sm,
              onPressed: null,
            ),
          ],
        ),
        const SizedBox(height: NeoSpacing.md),
        Row(
          children: <Widget>[
            NeoScanFab(
              onTap: () => _showToast('Tap FAB: Buka Kamera Struk'),
              onLongPress: () => _showToast('Long-Press FAB: Buka Catat Cepat'),
            ),
            const SizedBox(width: NeoSpacing.md),
            Expanded(
              child: Text(
                'Tap = Scan Struk Offline\nLong-Press = Catat Manual',
                style: NeoTypography.bodyMd(color: neo.inkSecondary),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEnvelopeGrid(NeoTheme neo) {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: NeoFolderCard(
                name: 'Makan',
                icon: NeoIconKey.makan,
                accentColor: neo.financeFood,
                allocated: 1200000,
                rolloverIn: 60000,
                totalSpent: 440000,
                onTap: () => _showToast('Buka detail Pos Makan'),
              ),
            ),
            const SizedBox(width: NeoSpacing.md),
            Expanded(
              child: NeoFolderCard(
                name: 'Jajan',
                icon: NeoIconKey.jajan,
                accentColor: neo.financeSnack,
                allocated: 400000,
                totalSpent: 320000,
                onTap: () => _showToast('Buka detail Pos Jajan'),
              ),
            ),
          ],
        ),
        const SizedBox(height: NeoSpacing.md),
        Row(
          children: <Widget>[
            Expanded(
              child: NeoFolderCard(
                name: 'Self-Reward',
                icon: NeoIconKey.selfReward,
                accentColor: neo.financeReward,
                allocated: 150000,
                totalSpent: 180000,
                onTap: () => _showToast('Pos Self-Reward jebol: tambal dari pos lain'),
              ),
            ),
            const SizedBox(width: NeoSpacing.md),
            Expanded(
              child: NeoFolderCard(
                name: 'Tabungan',
                icon: NeoIconKey.tabungan,
                accentColor: neo.financeSavings,
                allocated: 1500000,
                totalSpent: 0,
                onTap: () => _showToast('Buka detail Pos Tabungan'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInputsAndChips(NeoTheme neo) {
    final categories = <(String, NeoIconKey, Color, bool)>[
      ('Jajan', NeoIconKey.jajan, neo.financeSnack, true),
      ('Makan', NeoIconKey.makan, neo.financeFood, false),
      ('Bensin', NeoIconKey.bensin, neo.financeTransport, false),
      ('Tagihan', NeoIconKey.tagihan, neo.brandPrimary, false),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        NeoInputShell(
          controller: _quickInputController,
          labelText: 'Catat Cepat (Offline Parser)',
          hintText: 'Contoh: kopi kenangan 28rb',
          leading: NeoIcon(icon: NeoIconKey.bolt, size: 18, color: neo.inkPrimary),
          errorText: _showInputError ? 'Masukkan nama belanja dan nominal' : null,
        ),
        const SizedBox(height: NeoSpacing.sm),
        NeoPillChip(
          label: _showInputError ? 'Sembunyikan Error Input' : 'Uji Status Error Input',
          selected: _showInputError,
          selectedColor: neo.financeOverbudget,
          onTap: () => setState(() => _showInputError = !_showInputError),
        ),
        const SizedBox(height: NeoSpacing.md),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final (label, icon, color, aiSuggested) in categories)
              NeoPillChip(
                label: label,
                leadingIcon: icon,
                selected: _selectedChip == label,
                selectedColor: color,
                showAiSparkle: aiSuggested,
                onTap: () => setState(() => _selectedChip = label),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildNumpadShowcase(NeoTheme neo) {
    return NeoSurface(
      width: double.infinity,
      color: neo.surfaceCard,
      elevation: NeoElevation.md,
      borderRadius: neo.radiusLg,
      padding: const EdgeInsets.all(NeoSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Pos Aktif: $_selectedChip',
            style: NeoTypography.labelSm(color: neo.inkSecondary),
          ),
          const SizedBox(height: 6),
          ValueListenableBuilder<int>(
            valueListenable: _numpadController,
            builder: (context, amount, _) {
              return FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: NeoCurrencyText(
                  amount: amount,
                  scale: NeoCurrencyScale.hero,
                  color: neo.inkPrimary,
                ),
              );
            },
          ),
          const SizedBox(height: NeoSpacing.md),
          NeoNumpad(controller: _numpadController),
          const SizedBox(height: NeoSpacing.md),
          NeoButton(
            label: 'SIMPAN CONTOH',
            fullWidth: true,
            size: NeoButtonSize.lg,
            leadingIcon: NeoIconKey.check,
            onPressed: _saveDemoAmount,
          ),
        ],
      ),
    );
  }
}
