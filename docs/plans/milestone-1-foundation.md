# SakuSeru Milestone 0 & 1 — Offline Foundation & NeoBut Design System Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Bootstrap the 100% offline SakuSeru Flutter repository, pure financial math utilities (`IdrFormatter`, `PaydayDateUtils`, `BudgetCalculator`), and the complete NeoBut Custom Primitives Design System verified via unit/widget tests and an interactive `NeoCatalogScreen`.

**Architecture:** Because the workspace currently holds only documentation and `NeoBut.figcraft` (no Flutter project or Git repo initialized yet), Task 1 folds Milestone 0 scaffolding (`flutter create`, offline dependencies, bundled Poppins fonts, `id_merchant_dict.json`, strict lints) directly into the foundation. Tasks 2–3 establish zero-dependency pure Dart utilities (`IdrFormatter`, `PaydayDateUtils`, `BudgetCalculator`) so UI components never compute financial ratios inline, and Tasks 4–9 layer `NeoTheme` -> `NeoSurface` / `NeoPressable` / `NeoInputShell` -> composite finance widgets -> `NeoCatalogScreen` + an automated `coding_rules_guard_test.dart`.

**Tech Stack:** Flutter 3.x (Dart 3+), `flutter_riverpod` 2.x, `intl` (locale-free/custom integer grouping via `IdrFormatter`), bundled `Poppins` fonts (`400`, `500`, `600`, `700`), `flutter_test`.

**Spec:**
- Product & Scope: `docs/prd.md`, `docs/roadmap.md`, `docs/flows.md`
- Visual & UI Blueprint: `docs/design.md` + `NeoBut.figcraft` (Page 1 `🎨 NeoBut Design System` & Page 2 `Mobile Design`)
- Architecture, Data & OCR Contracts: `docs/architecture.md`, `docs/database.md`, `docs/ocr-pipeline.md`
- Guardrails: `docs/coding-rules.md`

---

## Workspace Audit & Multi-Milestone Plan Map

### Current Workspace Status (Verified)
- **Flutter Project:** **Not initialized yet** (`pubspec.yaml`, `lib/`, `test/`, `android/`, `ios/`, `assets/`, and `.git/` do not exist in `c:\1CodePerimental\NeoBut`).
- **Flutter CLI:** Not currently on the shell `PATH` in this environment — Task 1 Step 1 verifies/locates the Flutter SDK binary before scaffolding.
- **Design Assets Present:** `NeoBut.figcraft` (11 Design System boards + 12 Mobile screens) and `ref.jpeg`.
- **Legacy Doc Cleanup Needed:** `docs/database-schema.md` is a leftover v1 PostgreSQL/Supabase draft superseded by `docs/database.md` (v2.0 pure Drift/SQLite); Task 1 removes it per `docs/roadmap.md`.

### Subsystem Plan Breakdown (`docs/roadmap.md`)
Per scope decomposition rules, the full MVP spans four sequential, independently testable plans:
1. **`docs/plans/milestone-1-foundation.md` (THIS PLAN — Milestone 0 + Milestone 1 + Core Pure Math):** Project bootstrap, `IdrFormatter`, `PaydayDateUtils`, `BudgetCalculator` (with full TDD unit tests), all NeoBut tokens/primitives/components, `NeoCatalogScreen`, and automated coding-rules architecture guard tests.
2. **`docs/plans/milestone-2-domain-and-drift.md` (Milestone 2):** Domain entities, `lib/domain/contracts/*` (`IInputAdapter`, `IReceiptExtractor`, `ITransactionRepository`, `IEnvelopeRepository`, `IMerchantRuleRepository`, `IPeriodRepository`, `IBackupService`), `MerchantNormalizer`, `LocalQuickTextParser`, 3-Tier `CategoryResolver`, `StreakEngine`, `RecordTransactionUseCase` / `TransferEnvelopeUseCase` / `AllocatePaydayUseCase` / `ClosePeriodRolloverUseCase`, Drift SQLite schema + indexes, and unit tests for `CategoryResolver`, `LocalQuickTextParser`, and `RecordTransactionUseCase`.
3. **`docs/plans/milestone-3-4-flows-and-ocr.md` (Milestones 3 & 4):** `GoRouter` (`StatefulShellRoute` 4 tabs + `NeoScanFab`), `PaydayRitualScreen`, `DashboardScreen`, `EnvelopeDetailScreen`, `TransferEnvelopeSheet`, unified `NeoConfirmationSheet`, `ImagePreprocessor`, `SpatialLineParser` (with 15+ Indonesian receipt & QRIS bounding-box unit tests), `MlKitSpatialReceiptExtractor`, `CameraReceiptAdapter`, and `QrisShareSheetAdapter`.
4. **`docs/plans/milestone-5-rewards-backup-polish.md` (Milestone 5):** `ActivityRecapScreen`, `SelfRewardScreen`, `PeriodRolloverScreen` (geometric NeoBut confetti), `LocalBackupService` (`.sakuseru` SHA-256 JSON backup/restore + `.csv` export), `AppLockScreen` (`local_auth` + `flutter_secure_storage`), and `SettingsScreen`.

---

## Global Constraints

- **100% Full Offline:** Zero backend, zero login screen, zero cloud/network SDKs (`supabase_flutter`, `firebase_*`, `http`, `dio` are strictly forbidden in `pubspec.yaml`), and `<uses-permission android:name="android.permission.INTERNET"/>` must be absent from `android/app/src/main/AndroidManifest.xml`.
- **100% Custom NeoBut Primitives:** Forbidden to install `shadcn_flutter`, `flutter_shadcn_ui`, `HeroUI`, or use Material 3 styled widgets (`ElevatedButton`, `FilledButton`, `Card`, `Chip`) for primary UI.
- **No Raw Styling Outside Primitives:** Hex literals `Color(0x...)` may exist **only** in `lib/core/design_system/tokens/neo_colors.dart`. `Border.all` and `BoxShadow` are forbidden inside `lib/features/`.
- **Exact NeoBut Tokens (`docs/design.md` §2):**
  - Surfaces & Ink: `surfaceCanvas = #FAF7F0`, `surfaceCard = #FFFFFF`, `surfaceMuted = #F1EDE4`, `inkPrimary = #121212`, `inkSecondary = #4A4A4A`.
  - Semantic Finance: `brandPrimary = #FFD426`, `financeSafe = #22C55E`, `financeWarning = #FDE047`, `financeOverbudget = #FF4D6D`, `financeReward = #FF6B9D`, `financeSavings = #8B5CF6`, `financeTransport = #38BDF8`, `financeFood = #A3E635`, `financeSnack = #FF922B`, `financeAiGlow = #E9D5FF`.
  - Borders: `borderThin = 1.5`, `borderStandard = 2.0`, `borderHeavy = 2.5`.
  - Radii: `radiusSm = 8.0`, `radiusMd = 12.0`, `radiusLg = 16.0`, `radiusPill = 999.0`.
  - Hard Shadows (`blurRadius: 0`, `spreadRadius: 0`, color `inkPrimary`): `none = Offset.zero`, `sm = Offset(2, 2)`, `md = Offset(4, 4)`, `lg = Offset(6, 6)`.
- **Integer Rupiah & Tabular Figures:** All money values are `int` full Rupiah (never `double`). Every rendered Rupiah amount must go through `IdrFormatter` and `NeoCurrencyText` with `FontFeature.tabularFigures()`.
- **Centralized Domain Math:** Envelope remaining, ratio, health (`safe` / `warning` / `overbudget`), and daily `Safe-to-Spend` must only be computed in `BudgetCalculator`; payday cycle date clamping must only live in `PaydayDateUtils`.
- **Tactile & Accessible Controls:** `NeoPressable` enforces a `48x48dp` minimum hit area, `80ms` `Curves.easeOut` press translation `(dx * 0.75, dy * 0.75)`, shadow collapse to `NeoElevation.none`, and `HapticFeedback.lightImpact()` (`mediumImpact()` on long-press).

## Review Focus

1. **Negative, Zero & Billion-Rupiah Formatting (`−Rp 30.000`, `Rp 0`, `Rp 1.500.000.000`):** Overbudget cards in `NeoBut.figcraft` render the minus sign *before* `Rp` (`−Rp 30.000`), not `Rp -30.000`. Task 2 tests `0`, negative numbers, and 10-digit grouping.
2. **Zero/Negative Effective Envelope Limit & Last-Day Safe-to-Spend (`allocated + rolloverIn <= 0`, `today == periodEndDate`, `today > periodEndDate`):** Borrowing out of an envelope can reduce `limit = allocated + rolloverIn` to `<= 0` (must return ratio `0.0` and `EnvelopeHealth.overbudget`, never `NaN`/`Infinity`), and payday eve (`today == periodEndDate`) must divide by `1` day, never `0`. Task 3 pins all three boundaries.
3. **Payday Day `29/30/31` in Short Months (Feb 28 Non-Leap vs Feb 29 Leap vs Apr 30):** A user setting payday to `31` must have cycle boundaries clamped to the last valid day of short months without spilling into the next month. Task 3 tests Feb 2026 (`28`), Feb 2028 (`29`), and Apr 2026 (`30`).
4. **Accessible Hit Area on Compact Controls & Disabled Press Isolation:** A compact visual badge/chip (`height < 48`) wrapped in `NeoPressable` must still expose at least a `48x48` tap target, and disabled `NeoPressable` (`onTap == null && onLongPress == null`) must neither translate nor invoke callbacks. Task 4 tests both in `flutter_test`.
5. **Numpad `000` Overflow / Leading-Zero Guard & `NeoToast` Timer Cleanup:** Pressing `000` at `0` must remain `0`, pressing digits/shortcuts beyond max safe input (`999_999_999_999`, 12 digits) must clamp without integer overflow, and unmounting `NeoToast` before 4 seconds must cancel its internal `Timer` cleanly (`flutter test` fails on leaked pending timers). Task 8 pins all three.

---

## File Structure (Milestone 0 & 1)

```text
pubspec.yaml                                                   # Offline-only dependencies, Poppins font family, id_merchant_dict.json asset
analysis_options.yaml                                          # flutter_lints + strict-casts, strict-inference, strict-raw-types
assets/
├── fonts/Poppins-{Regular,Medium,SemiBold,Bold}.ttf           # Offline bundled Poppins weights (400, 500, 600, 700)
└── data/id_merchant_dict.json                                 # Seeded local Indonesian merchant keyword dictionary (v1)
lib/
├── main.dart                                                  # ProviderScope + MaterialApp(theme: NeoTheme) booting NeoCatalogScreen
├── core/
│   ├── errors/
│   │   └── app_exception.dart                                 # Sealed AppException + LedgerIntegrityException, BackupCorruptedException
│   ├── utils/
│   │   ├── idr_formatter.dart                                 # Pure int Rupiah dot-grouping formatter (Rp / −Rp / compact)
│   │   └── payday_date_utils.dart                             # Payday cycle start/end clamping for days 1..31 across short/leap months
│   └── design_system/
│       ├── design_system.dart                                 # Single barrel export for core/design_system
│       ├── tokens/
│       │   ├── neo_colors.dart                                # ONLY file permitted to define Color(0xFF...) constants
│       │   ├── neo_spacing.dart                               # 4pt/8pt spacing, border widths (1.5/2.0/2.5), radii (8/12/16/999)
│       │   └── neo_typography.dart                            # Poppins TextStyle builders + currency scale tokens
│       ├── theme/
│       │   └── neo_theme_extension.dart                       # NeoElevation enum, NeoTheme ThemeExtension, context.neoTheme getter
│       ├── primitives/
│       │   ├── neo_surface.dart                               # Solid ink border + 0-blur hard shadow container
│       │   ├── neo_pressable.dart                             # 80ms tactile press physics, 48x48dp hit target, haptic, semantics
│       │   └── neo_input_shell.dart                           # Focus (brandPrimary shadow) & error (financeOverbudget) TextField shell
│       ├── icons/
│       │   ├── neo_icon_key.dart                              # Canonical icon keys matching database.md (`ic_makan`, `ic_jajan`, etc.)
│       │   └── neo_icon.dart                                  # 24x24 2px rounded-stroke CustomPainter vector icons (zero Material font needed)
│       ├── components/
│       │   ├── neo_currency_text.dart                         # Tabular-figures Rupiah text widget (prefix + formatted integer)
│       │   ├── neo_icon_badge.dart                            # Bordered category square badge + NeoElevation.sm
│       │   ├── neo_pill_chip.dart                             # 1-tap category/filter chip with optional sparkle/badge
│       │   ├── neo_progress_bar.dart                          # 10px/12px bordered track + animated fill colored via EnvelopeHealth
│       │   ├── neo_button.dart                                # Variants (primary, secondary, reward, danger) × Sizes (sm, md, lg)
│       │   ├── neo_scan_fab.dart                              # 56x56 Sun Yellow FAB (tap = scan, long-press = manual entry)
│       │   ├── neo_folder_card.dart                           # Signature Tabbed Folder Envelope Card (tab % / JEBOL + balance + bar)
│       │   ├── neo_safe_to_spend_card.dart                    # Hero daily Safe-to-Spend card + streak chip + flexible total footer
│       │   ├── neo_numpad_key.dart                            # Single mechanical calculator key built on NeoPressable
│       │   ├── neo_numpad.dart                                # 4x3 mechanical keypad + +10rb/+25rb/+50rb/+100rb shortcuts + input controller
│       │   └── neo_toast.dart                                 # Ink-black floating toast + 4s auto-dismiss + Sun Yellow UNDO button
│       └── catalog/
│           └── neo_catalog_screen.dart                        # Interactive showcase of all NeoBut primitives & finance components
└── domain/
    └── services/
        └── budget_calculator.dart                             # Pure static financial math (remaining, ratio, health, Safe-to-Spend)
test/
├── core/
│   ├── utils/
│   │   ├── idr_formatter_test.dart
│   │   └── payday_date_utils_test.dart
│   └── design_system/
│       ├── neo_theme_and_currency_test.dart
│       ├── neo_primitives_test.dart
│       ├── neo_badges_and_progress_test.dart
│       ├── neo_buttons_test.dart
│       ├── neo_cards_test.dart
│       ├── neo_numpad_and_toast_test.dart
│       └── neo_catalog_screen_test.dart
├── domain/
│   └── services/
│       └── budget_calculator_test.dart
└── architecture/
    └── coding_rules_guard_test.dart                           # Automated static check enforcing docs/coding-rules.md
```

---

### Task 1: Initialize Offline Flutter Repository, Assets, Fonts & Strict Lints (Milestone 0)

**Files:**
- Delete: `docs/database-schema.md`
- Create/Modify: `pubspec.yaml`, `analysis_options.yaml`, `.gitignore`, `android/app/src/main/AndroidManifest.xml`
- Create: `assets/data/id_merchant_dict.json`
- Create: `assets/fonts/Poppins-Regular.ttf`, `assets/fonts/Poppins-Medium.ttf`, `assets/fonts/Poppins-SemiBold.ttf`, `assets/fonts/Poppins-Bold.ttf`
- Create: `lib/core/errors/app_exception.dart`
- Test: `test/core/errors/app_exception_test.dart`

**Interfaces:**
- Produces:
  - `sealed class AppException implements Exception { final String message; const AppException(this.message); }`
  - `final class LedgerIntegrityException extends AppException`
  - `final class BackupCorruptedException extends AppException`
  - `final class ReceiptUnreadableException extends AppException`
  - Bundled asset `assets/data/id_merchant_dict.json` with schema `{ "version": 1, "category_tags": { "<tag>": { "envelope_aliases": [...], "keywords": [...] } } }`

- [ ] **Step 1: Verify Flutter SDK availability & initialize Git + Flutter project in-place**

Verify `flutter --version` (if not on `PATH`, locate the local Flutter SDK `bin` folder and prepend to `$env:Path`; stop and report if Flutter SDK is not installed on the machine). Remove legacy v1 `docs/database-schema.md`, run `git init`, and scaffold Flutter in `c:\1CodePerimental\NeoBut`:

```powershell
Remove-Item -Path docs\database-schema.md -ErrorAction SilentlyContinue
git init
flutter create --org id.sakuseru --project-name sakuseru --platforms android,ios .
```

Expected: `pubspec.yaml`, `lib/main.dart`, `android/`, and `ios/` exist; `docs/database-schema.md` is gone.

- [ ] **Step 2: Configure offline-only `pubspec.yaml`, strip `INTERNET` permission, and bundle Poppins + `id_merchant_dict.json`**

Configure `pubspec.yaml` with Dart `>=3.4.0 <4.0.0` and **only** local packages from `docs/roadmap.md` (`flutter_riverpod`, `riverpod_annotation`, `go_router`, `drift`, `sqlite3_flutter_libs`, `path_provider`, `path`, `uuid`, `google_mlkit_text_recognition`, `image_picker`, `flutter_image_compress`, `receive_sharing_intent`, `file_picker`, `share_plus`, `local_auth`, `flutter_secure_storage`, `crypto`, `intl`; dev: `flutter_test`, `flutter_lints`, `drift_dev`, `riverpod_generator`, `build_runner`, `custom_lint`, `riverpod_lint`).
Remove `<uses-permission android:name="android.permission.INTERNET"/>` from `android/app/src/main/AndroidManifest.xml` (`debug` and `profile` manifests keep theirs for Flutter hot-reload).
Place OFL `Poppins-{Regular,Medium,SemiBold,Bold}.ttf` (`weight: 400, 500, 600, 700`) under `assets/fonts/` and register family `Poppins` plus `assets/data/id_merchant_dict.json` (seeded with the 6 Indonesian category tags: `fuel_transport`, `snack_coffee`, `food_meals`, `bills_utilities`, `self_reward`, `savings` from `docs/ocr-pipeline.md` §4).
Configure `analysis_options.yaml` with `include: package:flutter_lints/flutter.yaml` and `analyzer.language: { strict-casts: true, strict-inference: true, strict-raw-types: true }`.

- [ ] **Step 3: Write the failing test for `AppException` hierarchy & dictionary asset JSON validity**

Create `test/core/errors/app_exception_test.dart`:

```dart
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/core/errors/app_exception.dart';

void main() {
  test('AppException subtypes preserve user-facing message', () {
    const AppException err = LedgerIntegrityException('Total rincian tidak cocok.');
    expect(err.message, 'Total rincian tidak cocok.');
    expect(err, isA<LedgerIntegrityException>());
  });

  test('id_merchant_dict.json is valid v1 dictionary with Indonesian tags', () {
    final raw = File('assets/data/id_merchant_dict.json').readAsStringSync();
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    expect(decoded['version'], 1);
    final tags = decoded['category_tags'] as Map<String, dynamic>;
    expect(tags.keys, containsAll(['fuel_transport', 'snack_coffee', 'food_meals', 'bills_utilities']));
  });
}
```

- [ ] **Step 4: Run test to verify it fails**

Run: `flutter test test/core/errors/app_exception_test.dart`
Expected: FAIL (`uri_does_not_exist: 'package:sakuseru/core/errors/app_exception.dart'`).

- [ ] **Step 5: Implement `lib/core/errors/app_exception.dart` and minimal placeholder `lib/main.dart`**

Implement `sealed class AppException` with `LedgerIntegrityException`, `BackupCorruptedException`, and `ReceiptUnreadableException`, and remove the default counter boilerplate in `lib/main.dart` (along with deleting default `test/widget_test.dart`).

- [ ] **Step 6: Verify `flutter analyze` and `flutter test`**

Run: `flutter pub get && flutter analyze && flutter test`
Expected: `No issues found!` and `All tests passed!`.

- [ ] **Step 7: Commit**

```powershell
git add .
git commit -m "chore: bootstrap offline sakuseru flutter project and assets"
```

---

### Task 2: NeoBut Design Tokens, `NeoTheme`, `IdrFormatter` & `NeoCurrencyText`

**Files:**
- Create: `lib/core/design_system/tokens/neo_colors.dart`
- Create: `lib/core/design_system/tokens/neo_spacing.dart`
- Create: `lib/core/design_system/tokens/neo_typography.dart`
- Create: `lib/core/design_system/theme/neo_theme_extension.dart`
- Create: `lib/core/utils/idr_formatter.dart`
- Create: `lib/core/design_system/components/neo_currency_text.dart`
- Test: `test/core/utils/idr_formatter_test.dart`
- Test: `test/core/design_system/neo_theme_and_currency_test.dart`

**Interfaces:**
- Produces:
  - `enum NeoElevation { none, sm, md, lg }`
  - `class NeoTheme extends ThemeExtension<NeoTheme>` exposing all 15 color tokens (`surfaceCanvas`, `surfaceCard`, `surfaceMuted`, `inkPrimary`, `inkSecondary`, `brandPrimary`, `financeSafe`, `financeWarning`, `financeOverbudget`, `financeReward`, `financeSavings`, `financeTransport`, `financeFood`, `financeSnack`, `financeAiGlow`), border widths (`borderThin = 1.5`, `borderStandard = 2.0`, `borderHeavy = 2.5`), radii (`radiusSm = 8.0`, `radiusMd = 12.0`, `radiusLg = 16.0`, `radiusPill = 999.0`), `Offset shadowOffsetFor(NeoElevation elevation)`, and `ThemeData NeoTheme.lightThemeData()`.
  - `extension NeoThemeContextX on BuildContext { NeoTheme get neoTheme; }`
  - `abstract final class IdrFormatter`:
    - `static String formatDigits(int amount)` -> `'72.500'` (always non-negative magnitude grouped with `.`)
    - `static String format(int amount, {bool withSpace = true})` -> `'Rp 72.500'`, `'Rp 0'`, `'−Rp 30.000'` (Unicode minus `\u2212` placed **before** `Rp` when `amount < 0`)
    - `static String formatCompact(int amount)` -> `'Rp 1,5jt'`, `'Rp 50rb'`, `'−Rp 30rb'`
  - `enum NeoCurrencyScale { hero, card, row, compact }`
  - `class NeoCurrencyText extends StatelessWidget` (`amount: int`, `scale: NeoCurrencyScale`, `color: Color?`, `showPlusSign: bool = false`, `showPrefix: bool = true`) — renders prefix (`12px SemiBold`) + digits (`hero: 32 Bold -0.5`, `card: 20 Bold`, `row: 15 SemiBold`, `compact: 13 SemiBold`) with `const [FontFeature.tabularFigures()]`.

- [ ] **Step 1: Write the failing unit & widget tests**

Create `test/core/utils/idr_formatter_test.dart` and `test/core/design_system/neo_theme_and_currency_test.dart`:

```dart
// test/core/utils/idr_formatter_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/core/utils/idr_formatter.dart';

void main() {
  group('IdrFormatter', () {
    test('formats zero, thousands, millions, and billions with dot separators', () {
      expect(IdrFormatter.format(0), 'Rp 0');
      expect(IdrFormatter.format(72500), 'Rp 72.500');
      expect(IdrFormatter.format(1500000), 'Rp 1.500.000');
      expect(IdrFormatter.format(1500000000), 'Rp 1.500.000.000');
    });

    test('places Unicode minus sign before Rp for negative overbudget values', () {
      expect(IdrFormatter.format(-30000), '−Rp 30.000');
      expect(IdrFormatter.formatDigits(-30000), '30.000');
    });

    test('formats compact Indonesian shorthand rb and jt', () {
      expect(IdrFormatter.formatCompact(50000), 'Rp 50rb');
      expect(IdrFormatter.formatCompact(1260000), 'Rp 1,26jt');
      expect(IdrFormatter.formatCompact(-30000), '−Rp 30rb');
    });
  });
}
```

```dart
// test/core/design_system/neo_theme_and_currency_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/core/design_system/components/neo_currency_text.dart';
import 'package:sakuseru/core/design_system/theme/neo_theme_extension.dart';

void main() {
  test('NeoTheme maps exact elevation offsets from docs/design.md', () {
    const theme = NeoTheme.standard();
    expect(theme.shadowOffsetFor(NeoElevation.none), Offset.zero);
    expect(theme.shadowOffsetFor(NeoElevation.sm), const Offset(2, 2));
    expect(theme.shadowOffsetFor(NeoElevation.md), const Offset(4, 4));
    expect(theme.shadowOffsetFor(NeoElevation.lg), const Offset(6, 6));
    expect(theme.surfaceCanvas, const Color(0xFFFAF7F0));
    expect(theme.inkPrimary, const Color(0xFF121212));
    expect(theme.brandPrimary, const Color(0xFFFFD426));
  });

  testWidgets('NeoCurrencyText activates FontFeature.tabularFigures and negative prefix', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: NeoTheme.lightThemeData(),
        home: const Scaffold(
          body: NeoCurrencyText(amount: -30000, scale: NeoCurrencyScale.card),
        ),
      ),
    );

    expect(find.text('−Rp'), findsOneWidget);
    expect(find.text('30.000'), findsOneWidget);

    final amountText = tester.widget<Text>(find.text('30.000'));
    expect(amountText.style?.fontFeatures, contains(const FontFeature.tabularFigures()));
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/core/utils/idr_formatter_test.dart test/core/design_system/neo_theme_and_currency_test.dart`
Expected: FAIL (missing `idr_formatter.dart`, `neo_theme_extension.dart`, `neo_currency_text.dart`).

- [ ] **Step 3: Implement tokens, `NeoTheme`, `IdrFormatter`, and `NeoCurrencyText`**

Put all 15 hex constants exclusively in `neo_colors.dart`. Implement integer-only dot grouping in `IdrFormatter` (no `double` intermediate math for `format` / `formatDigits`). In `NeoCurrencyText`, render a `Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic)` pairing the prefix (`Rp` / `−Rp` / `+Rp`) with `IdrFormatter.formatDigits(amount)` using `FontFeature.tabularFigures()`.

- [ ] **Step 4: Run `flutter analyze` and tests**

Run: `flutter analyze && flutter test test/core/utils/idr_formatter_test.dart test/core/design_system/neo_theme_and_currency_test.dart`
Expected: PASS (`No issues found!`).

- [ ] **Step 5: Commit**

```powershell
git add lib/core/design_system/tokens lib/core/design_system/theme lib/core/utils/idr_formatter.dart lib/core/design_system/components/neo_currency_text.dart test/core/utils/idr_formatter_test.dart test/core/design_system/neo_theme_and_currency_test.dart
git commit -m "feat(design-system): add NeoTheme tokens, IdrFormatter, and NeoCurrencyText"
```

---

### Task 3: Pure Financial Math & Payday Date Utilities (`BudgetCalculator` + `PaydayDateUtils`)

**Files:**
- Create: `lib/core/utils/payday_date_utils.dart`
- Create: `lib/domain/services/budget_calculator.dart`
- Test: `test/core/utils/payday_date_utils_test.dart`
- Test: `test/domain/services/budget_calculator_test.dart`

**Interfaces:**
- Produces:
  - `abstract final class PaydayDateUtils`:
    - `static DateTime clampedPaydayForMonth(int year, int month, int paydayDay)` (clamps `paydayDay` `1..31` to `[1, DateUtils.getDaysInMonth(year, month)]`)
    - `static ({DateTime startDate, DateTime endDate}) currentCycleBounds({required DateTime referenceDate, required int paydayDay})` (if `referenceDate` >= clamped payday of `referenceDate.month`, cycle starts on that clamped payday and ends 1 day before next month's clamped payday; otherwise starts on previous month's clamped payday and ends 1 day before this month's clamped payday)
    - `static String toIsoDate(DateTime date)` (`YYYY-MM-DD`) and `static DateTime parseIsoDate(String ymd)`
  - `enum EnvelopeHealth { safe, warning, overbudget }`
  - `class EnvelopeBalanceSnapshot { final String id; final int allocated; final int rolloverIn; final int totalSpent; final bool includeInSafeToSpend; ... int get remaining => BudgetCalculator.remainingAmount(...); }`
  - `abstract final class BudgetCalculator` matching `docs/architecture.md` §4.E (`remainingAmount`, `remainingRatio`, `evaluateHealth`, `calculateSafeToSpendToday`).

- [ ] **Step 1: Write failing unit tests covering all Review Focus boundaries**

Create `test/core/utils/payday_date_utils_test.dart` and `test/domain/services/budget_calculator_test.dart`:

```dart
// test/core/utils/payday_date_utils_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/core/utils/payday_date_utils.dart';

void main() {
  group('PaydayDateUtils', () {
    test('clamps payday 31 in Feb non-leap (2026), Feb leap (2028), and April', () {
      expect(PaydayDateUtils.clampedPaydayForMonth(2026, 2, 31), DateTime(2026, 2, 28));
      expect(PaydayDateUtils.clampedPaydayForMonth(2028, 2, 31), DateTime(2028, 2, 29));
      expect(PaydayDateUtils.clampedPaydayForMonth(2026, 4, 31), DateTime(2026, 4, 30));
    });

    test('computes cycle start and end for standard payday 25 across month boundary', () {
      final bounds = PaydayDateUtils.currentCycleBounds(
        referenceDate: DateTime(2026, 11, 26),
        paydayDay: 25,
      );
      expect(bounds.startDate, DateTime(2026, 11, 25));
      expect(bounds.endDate, DateTime(2026, 12, 24));
    });

    test('computes cycle bounds when payday is 31 across Jan -> Feb 2026', () {
      final bounds = PaydayDateUtils.currentCycleBounds(
        referenceDate: DateTime(2026, 2, 10),
        paydayDay: 31,
      );
      expect(bounds.startDate, DateTime(2026, 1, 31));
      expect(bounds.endDate, DateTime(2026, 2, 27));
    });
  });
}
```

```dart
// test/domain/services/budget_calculator_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/domain/services/budget_calculator.dart';

void main() {
  group('BudgetCalculator', () {
    test('evaluates safe (>25%), warning (<=25%), and overbudget (<=0)', () {
      expect(
        BudgetCalculator.evaluateHealth(allocated: 100000, rolloverIn: 0, totalSpent: 74999),
        EnvelopeHealth.safe,
      );
      expect(
        BudgetCalculator.evaluateHealth(allocated: 100000, rolloverIn: 0, totalSpent: 75000),
        EnvelopeHealth.warning, // exact 0.25 boundary
      );
      expect(
        BudgetCalculator.evaluateHealth(allocated: 150000, rolloverIn: 0, totalSpent: 180000),
        EnvelopeHealth.overbudget,
      );
    });

    test('guards zero or negative effective limit without NaN or Infinity', () {
      expect(
        BudgetCalculator.remainingRatio(allocated: 0, rolloverIn: -20000, totalSpent: 0),
        0.0,
      );
      expect(
        BudgetCalculator.evaluateHealth(allocated: 0, rolloverIn: -20000, totalSpent: 0),
        EnvelopeHealth.overbudget,
      );
    });

    test('calculates Safe-to-Spend excluding non-flexible envelopes and handling last day', () {
      final envelopes = [
        const EnvelopeBalanceSnapshot(
          id: 'makan', allocated: 1200000, rolloverIn: 60000, totalSpent: 440000, includeInSafeToSpend: true,
        ), // 820.000
        const EnvelopeBalanceSnapshot(
          id: 'jajan', allocated: 400000, rolloverIn: 0, totalSpent: 320000, includeInSafeToSpend: true,
        ), // 80.000
        const EnvelopeBalanceSnapshot(
          id: 'reward', allocated: 150000, rolloverIn: 0, totalSpent: 180000, includeInSafeToSpend: true,
        ), // -30.000
        const EnvelopeBalanceSnapshot(
          id: 'tabungan', allocated: 1500000, rolloverIn: 0, totalSpent: 0, includeInSafeToSpend: false,
        ), // excluded
      ];

      // 870.000 / 12 days (Nov 26..Dec 7 inclusive) = 72.500
      expect(
        BudgetCalculator.calculateSafeToSpendToday(
          flexibleEnvelopes: envelopes,
          today: DateTime(2026, 11, 26, 14, 30),
          periodEndDate: DateTime(2026, 12, 7),
        ),
        72500,
      );

      // Last day of period: daysLeft == 1 -> full 870.000
      expect(
        BudgetCalculator.calculateSafeToSpendToday(
          flexibleEnvelopes: envelopes,
          today: DateTime(2026, 12, 7, 23, 59),
          periodEndDate: DateTime(2026, 12, 7),
        ),
        870000,
      );

      // Total flexible <= 0 -> clamps to 0
      expect(
        BudgetCalculator.calculateSafeToSpendToday(
          flexibleEnvelopes: const [
            EnvelopeBalanceSnapshot(
              id: 'makan', allocated: 100000, rolloverIn: 0, totalSpent: 150000, includeInSafeToSpend: true,
            ),
          ],
          today: DateTime(2026, 11, 26),
          periodEndDate: DateTime(2026, 12, 7),
        ),
        0,
      );
    });
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/core/utils/payday_date_utils_test.dart test/domain/services/budget_calculator_test.dart`
Expected: FAIL (files not found).

- [ ] **Step 3: Implement `PaydayDateUtils` and `BudgetCalculator`**

Implement `PaydayDateUtils` using integer year/month arithmetic (never `Duration(days: 30)`) and `BudgetCalculator` verbatim to the formulas in `docs/architecture.md` §4.E & `docs/database.md` §5.

- [ ] **Step 4: Run `flutter analyze` and tests**

Run: `flutter analyze && flutter test test/core/utils/payday_date_utils_test.dart test/domain/services/budget_calculator_test.dart`
Expected: PASS (`No issues found!`).

- [ ] **Step 5: Commit**

```powershell
git add lib/core/utils/payday_date_utils.dart lib/domain/services/budget_calculator.dart test/core/utils/payday_date_utils_test.dart test/domain/services/budget_calculator_test.dart
git commit -m "feat(domain): add PaydayDateUtils and BudgetCalculator with boundary tests"
```

---

### Task 4: Core NeoBut Primitives (`NeoSurface`, `NeoPressable`, `NeoInputShell`)

**Files:**
- Create: `lib/core/design_system/primitives/neo_surface.dart`
- Create: `lib/core/design_system/primitives/neo_pressable.dart`
- Create: `lib/core/design_system/primitives/neo_input_shell.dart`
- Test: `test/core/design_system/neo_primitives_test.dart`

**Interfaces:**
- Consumes: `NeoTheme`, `NeoElevation` from Task 2.
- Produces:
  - `class NeoSurface extends StatelessWidget` (`child`, `color`, `elevation = NeoElevation.md`, `borderRadius = 12.0`, `borderWidth`, `borderColor`, `shadowColor`, `padding`, `width`, `height`, `clipBehavior = Clip.none`).
  - `class NeoPressable extends StatefulWidget` (`child`, `onTap`, `onLongPress`, `color`, `elevation = NeoElevation.md`, `borderRadius = 10.0`, `borderWidth`, `padding`, `width`, `height`, `enableHaptic = true`, `semanticLabel`) — enforces `ConstrainedBox(constraints: const BoxConstraints(minWidth: 48, minHeight: 48))` + `HitTestBehavior.opaque` + `80ms` press translation.
  - `class NeoInputShell extends StatefulWidget` (`controller`, `focusNode`, `hintText`, `labelText`, `errorText`, `leading`, `trailing`, `keyboardType`, `textInputAction`, `onChanged`, `onSubmitted`, `readOnly = false`, `onTap`) — default shadow `NeoElevation.md` in `inkPrimary`; when focused (and `errorText == null`), shadow color switches to `neo.brandPrimary`; when `errorText != null`, border & shadow switch to `neo.financeOverbudget` and renders the error caption below.

- [ ] **Step 1: Write failing widget tests for all three primitives**

Create `test/core/design_system/neo_primitives_test.dart` asserting:
1. `NeoSurface` paints `Border.all(color: Color(0xFF121212), width: 2.0)` and `BoxShadow(blurRadius: 0, spreadRadius: 0, offset: Offset(4, 4))`.
2. `NeoPressable` wrapping a `20x20` child still renders a `Size` with `width >= 48 && height >= 48`, collapses shadow to `null` on `tester.press` (`onTapDown`), and fires `onTap` on release.
3. Disabled `NeoPressable` (`onTap: null`) uses `neo.surfaceMuted`, `Opacity.opacity == 0.55`, and `boxShadow == null`.
4. `NeoInputShell` switches shadow color to `brandPrimary` when focused and renders `errorText` with `financeOverbudget` border when `errorText` is non-null.

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/core/design_system/neo_primitives_test.dart`
Expected: FAIL (missing primitive files).

- [ ] **Step 3: Implement `NeoSurface`, `NeoPressable`, and `NeoInputShell`**

Follow `docs/design.md` §4.A–C blueprints, adding `borderColor` / `shadowColor` overrides on `NeoSurface` so `NeoInputShell` reuses `NeoSurface` directly instead of duplicating `BoxDecoration`.

- [ ] **Step 4: Run `flutter analyze` and tests**

Run: `flutter analyze && flutter test test/core/design_system/neo_primitives_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```powershell
git add lib/core/design_system/primitives test/core/design_system/neo_primitives_test.dart
git commit -m "feat(design-system): implement NeoSurface, NeoPressable, and NeoInputShell primitives"
```

---

### Task 5: Custom 2px Vector Icons, `NeoIconBadge`, `NeoPillChip` & `NeoProgressBar`

**Files:**
- Create: `lib/core/design_system/icons/neo_icon_key.dart`
- Create: `lib/core/design_system/icons/neo_icon.dart`
- Create: `lib/core/design_system/components/neo_icon_badge.dart`
- Create: `lib/core/design_system/components/neo_pill_chip.dart`
- Create: `lib/core/design_system/components/neo_progress_bar.dart`
- Test: `test/core/design_system/neo_badges_and_progress_test.dart`

**Interfaces:**
- Consumes: `NeoTheme`, `NeoSurface`, `NeoPressable`, `EnvelopeHealth`, `BudgetCalculator`.
- Produces:
  - `enum NeoIconKey` with `final String storageKey` matching `docs/design.md` §6 & `docs/database.md` (`ic_makan`, `ic_jajan`, `ic_bensin`, `ic_self_reward`, `ic_tabungan`, `ic_tagihan`, `ic_scan_receipt`, `ic_qris_import`, `ic_split_bill`, `ic_ai_sparkle`, `ic_streak_flame`, `ic_transfer_envelope`, `ic_home`, `ic_rekap`, `ic_settings`, `ic_plus`, `ic_bolt`, `ic_bell`, `ic_close`, `ic_back`, `ic_backspace`, `ic_check`) + `static NeoIconKey fromStorageKey(String key)`.
  - `class NeoIcon extends StatelessWidget` (`icon: NeoIconKey`, `size: double = 22`, `color: Color?`, `strokeWidth: double = 2.0`) drawn via `CustomPainter` with `StrokeCap.round` and `StrokeJoin.round` (matching `NeoBut.figcraft` `FinIcon/*`).
  - `class NeoIconBadge extends StatelessWidget` (`icon: NeoIconKey`, `backgroundColor: Color`, `size: double = 36`, `elevation: NeoElevation = NeoElevation.sm`).
  - `class NeoPillChip extends StatelessWidget` (`label: String`, `selected: bool`, `onTap: VoidCallback?`, `selectedColor: Color?`, `leadingIcon: NeoIconKey?`, `showAiSparkle: bool = false`).
  - `class NeoProgressBar extends StatelessWidget` (`allocated: int`, `rolloverIn: int = 0`, `totalSpent: int`, `height: double = 10.0`) — delegates ratio & health to `BudgetCalculator`; when `EnvelopeHealth.overbudget`, renders a full-width `financeOverbudget` fill bar (matching our `NeoBut.figcraft` `Self-Reward` ruling so overbudget never looks like an empty `0%` bar); animates width changes smoothly via `AnimatedFractionallySizedBox` (`220ms`, `Curves.easeOutBack`).

- [ ] **Step 1: Write failing tests for icon key resolution, chip selection, and `NeoProgressBar` health colors**

Create `test/core/design_system/neo_badges_and_progress_test.dart` verifying:
1. `NeoIconKey.fromStorageKey('ic_jajan') == NeoIconKey.jajan` and unknown keys fall back safely to `NeoIconKey.makan`.
2. `NeoPillChip(label: 'Jajan', selected: true, showAiSparkle: true, onTap: ...)` renders the sparkle icon and fires `onTap`.
3. `NeoProgressBar` uses `financeSafe` at `65%` remaining, `financeWarning` at `20%` remaining (`allocated: 400000, totalSpent: 320000`), and `financeOverbudget` with `widthFactor == 1.0` when `totalSpent > allocated`.

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/core/design_system/neo_badges_and_progress_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `NeoIconKey`, `NeoIcon`, `NeoIconBadge`, `NeoPillChip`, and `NeoProgressBar`**

Compose `NeoIconBadge` on `NeoSurface(borderWidth: neo.borderThin, borderRadius: neo.radiusSm, elevation: elevation)` and `NeoPillChip` on `NeoPressable`.

- [ ] **Step 4: Run `flutter analyze` and tests**

Run: `flutter analyze && flutter test test/core/design_system/neo_badges_and_progress_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```powershell
git add lib/core/design_system/icons lib/core/design_system/components/neo_icon_badge.dart lib/core/design_system/components/neo_pill_chip.dart lib/core/design_system/components/neo_progress_bar.dart test/core/design_system/neo_badges_and_progress_test.dart
git commit -m "feat(design-system): add custom 2px NeoIcon, NeoIconBadge, NeoPillChip, and NeoProgressBar"
```

---

### Task 6: Tactile Action Controls (`NeoButton` & `NeoScanFab`)

**Files:**
- Create: `lib/core/design_system/components/neo_button.dart`
- Create: `lib/core/design_system/components/neo_scan_fab.dart`
- Test: `test/core/design_system/neo_buttons_test.dart`

**Interfaces:**
- Consumes: `NeoTheme`, `NeoPressable`, `NeoIcon`, `NeoIconKey`.
- Produces:
  - `enum NeoButtonVariant { primary, secondary, reward, danger }` (`primary -> brandPrimary`, `secondary -> surfaceCard`, `reward -> financeReward`, `danger -> financeOverbudget`)
  - `enum NeoButtonSize { sm, md, lg }` (visual heights `40 / 48 / 54`, wrapped in `NeoPressable` so even `sm` keeps a `>= 48dp` hit area)
  - `class NeoButton extends StatelessWidget` (`label: String`, `onPressed: VoidCallback?`, `variant = NeoButtonVariant.primary`, `size = NeoButtonSize.md`, `leadingIcon: NeoIconKey?`, `fullWidth: bool = false`)
  - `class NeoScanFab extends StatelessWidget` (`onTap: VoidCallback`, `onLongPress: VoidCallback`) — `56x56`, `brandPrimary`, `borderHeavy (2.5)`, `radiusLg (16.0)`, `NeoElevation.lg`, `NeoIconKey.scanReceipt`.

- [ ] **Step 1: Write failing widget tests for `NeoButton` variants and `NeoScanFab` tap vs long-press**

Create `test/core/design_system/neo_buttons_test.dart` asserting:
1. `NeoButton` renders each variant's exact `NeoTheme` color and disables cleanly when `onPressed: null`.
2. `NeoScanFab` measures `56x56`, triggers `onTap` on tap (camera route trigger), and triggers `onLongPress` on long-press (quick manual entry trigger).

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/core/design_system/neo_buttons_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `NeoButton` and `NeoScanFab`**

Compose both strictly on `NeoPressable`.

- [ ] **Step 4: Run `flutter analyze` and tests**

Run: `flutter analyze && flutter test test/core/design_system/neo_buttons_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```powershell
git add lib/core/design_system/components/neo_button.dart lib/core/design_system/components/neo_scan_fab.dart test/core/design_system/neo_buttons_test.dart
git commit -m "feat(design-system): add NeoButton and NeoScanFab action controls"
```

---

### Task 7: Signature Finance Cards (`NeoFolderCard` & `NeoSafeToSpendCard`)

**Files:**
- Create: `lib/core/design_system/components/neo_folder_card.dart`
- Create: `lib/core/design_system/components/neo_safe_to_spend_card.dart`
- Test: `test/core/design_system/neo_cards_test.dart`

**Interfaces:**
- Consumes: `NeoTheme`, `NeoSurface`, `NeoPressable`, `NeoIconBadge`, `NeoCurrencyText`, `NeoProgressBar`, `BudgetCalculator`, `IdrFormatter`.
- Produces:
  - `class NeoFolderCard extends StatelessWidget`:
    - Props: `name: String`, `icon: NeoIconKey`, `accentColor: Color`, `allocated: int`, `rolloverIn: int = 0`, `totalSpent: int`, `onTap: VoidCallback?`.
    - Geometry matching `NeoBut.figcraft`: top-left folder tab (`borderRadius: BorderRadius.vertical(top: Radius.circular(8))`, `2px` top/left/right border, no bottom border, filled with `accentColor`, displaying `JEBOL` when `EnvelopeHealth.overbudget` else `${(ratio * 100).round()}%`) sitting flush (`0px` gap) above the `NeoSurface` white card body (` NeoElevation.md`, `borderRadius: 12`, `padding: EdgeInsets.all(14)`), containing `NeoIconBadge` + single-line `Ellipsis` `name`, `NeoCurrencyText` (colored `financeOverbudget` when overbudget), `NeoProgressBar`, and `"dari ${IdrFormatter.format(allocated + rolloverIn)}"`.
  - `class NeoSafeToSpendCard extends StatelessWidget`:
    - Props: `safeToSpendToday: int`, `daysUntilPayday: int`, `totalFlexibleRemaining: int`, `streakCount: int?`.
    - Geometry matching `NeoBut.figcraft` `Dashboard — Home`: `NeoSurface` (`borderHeavy 2.5`, `radiusLg 16`, `NeoElevation.lg`, `brandPrimary` when `safeToSpendToday > 0` else `financeReward` supportive zero-guilt tone per `docs/design.md` §5 & `docs/flows.md` §3), `"● AMAN HARI INI"` status pill, `NeoCurrencyText(scale: NeoCurrencyScale.hero)` + `"/ hari"`, `"$daysUntilPayday hari menuju gajian"`, `2px` ink divider, and `"dari ${IdrFormatter.format(totalFlexibleRemaining)} sisa pos fleksibel"`.

- [ ] **Step 1: Write failing widget tests for healthy, warning, and `JEBOL` cards + `390px` 2-column layout**

Create `test/core/design_system/neo_cards_test.dart` asserting:
1. Healthy `NeoFolderCard` (`Makan`: `allocated: 1200000, rolloverIn: 60000, totalSpent: 440000`) renders tab `'65%'`, `'Rp'` + `'820.000'`, and `'dari Rp 1.260.000'`.
2. Overbudget `NeoFolderCard` (`Self-Reward`: `allocated: 150000, totalSpent: 180000`) renders tab `'JEBOL'` and `'−Rp'` + `'30.000'`.
3. Two `NeoFolderCard`s side-by-side inside a `390px`-wide viewport (`20px` horizontal padding, `12px` gap) including `Rp 1.500.000` (`Tabungan`) and `'Self-Reward'` produce zero Flutter layout overflow errors.
4. `NeoSafeToSpendCard` renders `Rp 72.500`, `'12 hari menuju gajian'`, and switches surface tone cleanly when `safeToSpendToday == 0`.

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/core/design_system/neo_cards_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `NeoFolderCard` and `NeoSafeToSpendCard`**

Use `FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft)` around `NeoCurrencyText` inside `NeoFolderCard` so 9–10 digit Rupiah figures never overflow narrow mobile columns.

- [ ] **Step 4: Run `flutter analyze` and tests**

Run: `flutter analyze && flutter test test/core/design_system/neo_cards_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```powershell
git add lib/core/design_system/components/neo_folder_card.dart lib/core/design_system/components/neo_safe_to_spend_card.dart test/core/design_system/neo_cards_test.dart
git commit -m "feat(design-system): implement NeoFolderCard and NeoSafeToSpendCard"
```

---

### Task 8: Mechanical Entry & Undo Feedback (`NeoNumpadKey`, `NeoNumpad`, `NeoToast`)

**Files:**
- Create: `lib/core/design_system/components/neo_numpad_key.dart`
- Create: `lib/core/design_system/components/neo_numpad.dart`
- Create: `lib/core/design_system/components/neo_toast.dart`
- Test: `test/core/design_system/neo_numpad_and_toast_test.dart`

**Interfaces:**
- Consumes: `NeoTheme`, `NeoSurface`, `NeoPressable`, `NeoIcon`, `NeoIconKey`.
- Produces:
  - `class NeoNumpadController extends ValueNotifier<int>` (`maxAmount = 999999999999`):
    - `void inputDigit(int digit)` (`0..9`, clamps at `maxAmount`, ignores `0` at `0`)
    - `void inputTripleZero()` (`* 1000` when `value > 0` and `value * 1000 <= maxAmount`; stays `0` at `0`)
    - `void addShortcut(int delta)` (`+10000`, `+25000`, `+50000`, `+100000`, clamped to `maxAmount`)
    - `void backspace()` (`value ~/ 10`)
    - `void clear()` (`value = 0`)
  - `class NeoNumpadKey extends StatelessWidget` (`label: String?`, `icon: NeoIconKey?`, `color: Color?`, `onTap: VoidCallback`, `onLongPress: VoidCallback?`)
  - `class NeoNumpad extends StatelessWidget` (`controller: NeoNumpadController`, `showShortcuts: bool = true`) — renders `+10rb / +25rb / +50rb / +100rb` row + 4×3 mechanical grid (`1–9`, `000`, `0`, `⌫` with long-press `clear()`).
  - `class NeoToast extends StatefulWidget` (`message: String`, `onUndo: VoidCallback?`, `onDismissed: VoidCallback?`, `duration: Duration = const Duration(seconds: 4)`) — `#121212` `inkPrimary` banner, white bold message, `#FFD426` `UNDO` button, and internal `Timer` cancelled in `dispose()`.

- [ ] **Step 1: Write failing tests for `NeoNumpadController`, `NeoNumpad` UI, and `NeoToast` 4s timer / dispose**

Create `test/core/design_system/neo_numpad_and_toast_test.dart` asserting:
1. Tapping `'000'` when controller is `0` leaves value at `0`; tapping `'2'`, `'8'`, `'000'` produces `28000`; tapping `'+10rb'` produces `38000`; tapping backspace (`NeoIconKey.backspace`) produces `3800`.
2. Adding digits or `+100rb` past `999_999_999_999` clamps at `999_999_999_999` without overflow.
3. `NeoToast` calls `onUndo` when `'UNDO'` is tapped, calls `onDismissed` after `tester.pump(const Duration(seconds: 4))`, and leaves **zero pending timers** when disposed after `1` second.

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/core/design_system/neo_numpad_and_toast_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `NeoNumpadKey`, `NeoNumpadController`, `NeoNumpad`, and `NeoToast`**

Build all keys on `NeoPressable(elevation: NeoElevation.sm, borderRadius: 12)` and `NeoToast` on `NeoSurface(color: neo.inkPrimary, elevation: NeoElevation.md)`.

- [ ] **Step 4: Run `flutter analyze` and tests**

Run: `flutter analyze && flutter test test/core/design_system/neo_numpad_and_toast_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```powershell
git add lib/core/design_system/components/neo_numpad_key.dart lib/core/design_system/components/neo_numpad.dart lib/core/design_system/components/neo_toast.dart test/core/design_system/neo_numpad_and_toast_test.dart
git commit -m "feat(design-system): add mechanical NeoNumpad and 4s Undo NeoToast"
```

---

### Task 9: Barrel Export, `NeoCatalogScreen`, App Entrypoint & Automated Coding-Rules Guard

**Files:**
- Create: `lib/core/design_system/design_system.dart`
- Create: `lib/core/design_system/catalog/neo_catalog_screen.dart`
- Modify: `lib/main.dart`
- Test: `test/core/design_system/neo_catalog_screen_test.dart`
- Test: `test/architecture/coding_rules_guard_test.dart`

**Interfaces:**
- Consumes: All Milestone 1 exports via `lib/core/design_system/design_system.dart`.
- Produces:
  - `class NeoCatalogScreen extends StatefulWidget` — interactive scrollable gallery organized into 6 live sections: `1. Palette & Elevation`, `2. Currency Typography`, `3. Buttons & Scan FAB`, `4. Safe-to-Spend & Folder Envelopes (Safe / Warning / JEBOL)`, `5. Inputs & Pill Chips`, `6. Live Mechanical NeoNumpad & Triggerable NeoToast`.
  - `class SakuSeruApp extends StatelessWidget` in `lib/main.dart` wrapped in `ProviderScope`, applying `NeoTheme.lightThemeData()`, booting `NeoCatalogScreen` (ready for Milestone 3 `GoRouter` swap).
  - Automated static guard test `test/architecture/coding_rules_guard_test.dart` enforcing `docs/coding-rules.md` §1–§3 across `pubspec.yaml`, `AndroidManifest.xml`, and `lib/`.

- [ ] **Step 1: Write failing tests for `NeoCatalogScreen` and `coding_rules_guard_test.dart`**

Create `test/core/design_system/neo_catalog_screen_test.dart` (mounts `ProviderScope(child: SakuSeruApp())`, scrolls through all 6 catalog sections, taps `+25rb` on the live numpad and triggers `NeoToast` without errors) and `test/architecture/coding_rules_guard_test.dart`:

```dart
// test/architecture/coding_rules_guard_test.dart
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('pubspec.yaml contains zero forbidden cloud, HTTP, or third-party UI packages', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final forbidden in [
      'supabase',
      'firebase_',
      'http:',
      'dio:',
      'shadcn_flutter',
      'flutter_shadcn_ui',
    ]) {
      expect(pubspec.contains(forbidden), isFalse, reason: 'Forbidden dependency: $forbidden');
    }
  });

  test('main AndroidManifest.xml does not request android.permission.INTERNET', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest.contains('android.permission.INTERNET'), isFalse);
  });

  test('Color(0x...) literals only appear in neo_colors.dart', () {
    final dartFiles = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));

    for (final file in dartFiles) {
      final normalized = file.path.replaceAll('\\', '/');
      if (normalized.endsWith('core/design_system/tokens/neo_colors.dart')) continue;
      final content = file.readAsStringSync();
      expect(
        RegExp(r'Color\(\s*0x').hasMatch(content),
        isFalse,
        reason: 'Raw hex Color literal found outside neo_colors.dart in $normalized',
      );
    }
  });

  test('lib/features/ (when present) contains zero raw Border.all or BoxShadow calls', () {
    final featuresDir = Directory('lib/features');
    if (!featuresDir.existsSync()) return;
    for (final file in featuresDir.listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;
      final content = file.readAsStringSync();
      expect(content.contains('Border.all('), isFalse, reason: 'Use NeoSurface in ${file.path}');
      expect(content.contains('BoxShadow('), isFalse, reason: 'Use NeoSurface in ${file.path}');
    }
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/core/design_system/neo_catalog_screen_test.dart test/architecture/coding_rules_guard_test.dart`
Expected: FAIL (`neo_catalog_screen.dart` and `SakuSeruApp` not yet created).

- [ ] **Step 3: Implement `design_system.dart`, `NeoCatalogScreen`, and `SakuSeruApp` in `lib/main.dart`**

Ensure zero `Color(0x...)` literals appear outside `neo_colors.dart` and every interactive element in `NeoCatalogScreen` uses `NeoButton`, `NeoScanFab`, `NeoPillChip`, `NeoFolderCard`, `NeoInputShell`, `NeoNumpad`, and `NeoToast`.

- [ ] **Step 4: Run full Milestone 1 verification suite**

Run: `flutter analyze && flutter test`
Expected: `No issues found!` and `100%` of unit, widget, and architecture guard tests PASS.

- [ ] **Step 5: Commit**

```powershell
git add lib/core/design_system/design_system.dart lib/core/design_system/catalog/neo_catalog_screen.dart lib/main.dart test/core/design_system/neo_catalog_screen_test.dart test/architecture/coding_rules_guard_test.dart
git commit -m "feat(design-system): add NeoCatalogScreen and automated coding-rules guard tests"
```
