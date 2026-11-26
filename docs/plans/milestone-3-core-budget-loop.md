# SakuSeru Milestone 3 — Onboarding Instan, Dashboard & Amplop Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Turn the tested Milestone 1 design system and Milestone 2 domain/Drift layer into a usable offline app: a user opens SakuSeru, sets up payday in under 60 seconds with no login, sees Safe-to-Spend and envelope folders, records spending through Quick Text or Manual entry with a 4-second Undo, and rescues an overbudget envelope.

**Architecture:** Screens live in `lib/features/` and only compose `core/design_system/` primitives plus Riverpod providers from `lib/core/providers/`. Every money number on screen comes from `BudgetCalculator` (new pure helpers added in Task 1), every save goes `IInputAdapter -> TransactionDraft -> ConfirmedTransactionInput -> RecordTransactionUseCase`, and navigation is one `GoRouter` (`StatefulShellRoute` with 4 tabs, a redirect guard on the active period, and modal routes).

**Tech Stack:** Dart `^3.14.0` / Flutter `3.50.1`, `material_ui: ^1.1.0` (never `package:flutter/material.dart`), `flutter_riverpod: ^3.5.0` (plain `Notifier`/`NotifierProvider`, no codegen), `go_router: ^18.1.4`, `drift` in-memory DB for tests, `flutter_test`.

**Spec:**
- Routes, screens, UI-state matrix, micro-copy: `docs/flows.md` (§1, §2 Flow A–C, §3, §4)
- Components & layout: `docs/design.md`, `NeoBut.figcraft`, `docs/superpowers/plans/2026-11-26-mobile-dashboard-design.md`
- Contracts & folder layout: `docs/architecture.md` (§4, §5)
- Formulas & schema: `docs/database.md` (§5)
- Guardrails: `docs/coding-rules.md`
- Checklist: `docs/roadmap.md` (§Milestone 3)

---

## Global Constraints

- **100% offline:** no network/cloud package in `pubspec.yaml`, no `android.permission.INTERNET`, no login screen. First launch with no active period goes straight to `/payday-setup`.
- **100% custom primitives:** screens compose `NeoSurface`, `NeoPressable`, `NeoInputShell`, `NeoButton`, `NeoPillChip`, `NeoFolderCard`, `NeoSafeToSpendCard`, `NeoNumpad`, `NeoToast` and the components added in Task 2. No `ElevatedButton`, `Card`, `Chip`, `FloatingActionButton`, `Colors.*`, or raw `Color(0x...)`.
- **`lib/features/` guard (already enforced by `coding_rules_guard_test.dart`):** the files must not contain `Border.all(`, `BoxShadow(`, the substring `Drift`, or `data/local/`. Features read data only through providers in `lib/core/providers/`.
- **Single door:** the only transaction write is `RecordTransactionUseCase`; the only envelope-to-envelope move is `TransferEnvelopeUseCase`; the only period creation is `AllocatePaydayUseCase`. No repository write from a widget or controller.
- **No money math in widgets or controllers:** remaining, ratio, health, Safe-to-Spend, days left, unallocated amount, template split all call `BudgetCalculator`. Rupiah is `int` only; slider and numpad mappings use integer arithmetic (no `double * amount`).
- **Formatting:** `IdrFormatter` / `NeoCurrencyText` for every amount; `MerchantNormalizer.normalize` for envelope-name comparison; `PaydayDateUtils` for dates.
- **Micro-copy:** Indonesian, relaxed and zero-guilt (`docs/flows.md` §4). Tap targets are at least 48×48dp. Locking the budget fires `HapticFeedback.mediumImpact()`.
- **Widget tests and Drift timers:** widget tests override stream providers with `Stream.value(...)` (`activePeriodStreamProvider`, `activeEnvelopesStreamProvider`, `appSettingsStreamProvider`) so no Drift watcher stays alive. Use cases that need a database run on `AppDatabase.inMemory()` and are read without listening to streams. Only Task 8's end-to-end test uses a real database with live streams, inside `tester.runAsync`.

## Out of Scope (Explicit Rulings)

- **Scan FAB tap** opens a `/scan` placeholder (`ReceiptCameraScreen` with an empty state and a "Catat Manual" button); the camera/OCR pipeline is Milestone 4. **Long-press** opens the manual sheet as specified.
- **Riwayat, Reward, Atur tabs** are empty-state placeholders with the `docs/flows.md` §3 copy; their real screens are Milestone 5.
- **Deferred to Milestone 5:** geometric confetti on locking the budget, the "Gajian baru tiba" rollover banner with its CTA and `PeriodRolloverScreen`, editing an envelope's allocation, Settings, Backup. **Deferred to Milestone 4:** split-item toggle and OCR confidence UI wiring beyond the badge component reuse.
- `AppLockScreen` (`/lock`) is Milestone 5.

## Review Focus

1. **Non-round income:** `Rp 4.123.457` with 3 selected pos and the 50-30-20 template must split to an exact sum, and the slider must be able to reach `Sisa Belum Dibagi = Rp 0` even when the income is not a multiple of the slider step. Pinned in Task 1 (`splitByWeights`) and Task 4 (`applyTemplate`, `setAllocation`).
2. **Auto-guessed category must not train memory:** saving without touching the chip must not create a `merchant_category_rules` row; tapping a chip must. Pinned in Task 5.
3. **Double-tap on SIMPAN:** two rapid taps create exactly one transaction. Pinned in Task 5.
4. **Period past its end date but not closed:** days-left clamps to 1, `isPeriodOverdue` is true, and the dashboard shows a notice instead of a negative countdown. Pinned in Task 1 and Task 6.
5. **Borrowed-from envelope has no visible row:** `watchByEnvelope` lists the transfer audit only on the destination, so the source envelope's detail must show the signed "Pinjaman antar pos" line from `rolloverInAmount`, and a transfer audit row never offers Undo. Pinned in Task 7.

---

## File Structure (Milestone 3)

```text
lib/
├── main.dart                                                  # Modify: bootstrap DB + dictionary, MaterialApp.router
├── core/
│   ├── bootstrap/app_bootstrap.dart                           # Create: openDefault DB + asset dictionary loader
│   ├── router/app_router.dart                                 # Create: GoRouter, shell branches, redirect guard
│   ├── providers/
│   │   ├── clock_provider.dart                                # Create: injectable "now"
│   │   ├── presentation_providers.dart                        # Create: dashboard snapshot, envelope summary/transactions
│   │   └── app_toast_provider.dart                            # Create: undoable/info toast state
│   ├── utils/payday_date_utils.dart                           # Modify: periodLabel(endDate)
│   └── design_system/
│       ├── design_system.dart                                 # Modify: export new components
│       ├── theme/neo_theme_extension.dart                     # Modify: accentForToken(String)
│       └── components/
│           ├── neo_bottom_nav.dart                            # Create: 4 tabs + center NeoScanFab
│           ├── neo_allocation_slider.dart                     # Create: integer-step draggable slider
│           ├── neo_notice.dart                                # Create: info/warning/error banner with action
│           ├── neo_empty_state.dart                           # Create: icon + title + message + CTA
│           ├── neo_skeleton.dart                              # Create: Warm Sand loading block
│           └── neo_bottom_sheet.dart                          # Create: showNeoBottomSheet + NeoSheetFrame
├── domain/
│   ├── entities/
│   │   ├── envelope_preset.dart                               # Create: EnvelopePreset + 6 defaults
│   │   └── transaction_draft.dart                             # Modify: withEdits, ConfirmedTransactionInput.fromDraft
│   └── services/
│       ├── budget_calculator.dart                             # Modify: daysRemaining, totalFlexibleRemaining, unallocatedAmount, splitByWeights, allocateByBucketWeights
│       └── dashboard_snapshot_builder.dart                    # Create: DashboardSnapshot + builder
└── features/
    ├── shell/{app_shell.dart, app_toast_host.dart}
    ├── onboarding_payday/{payday_ritual_controller.dart, payday_ritual_screen.dart, payday_step_income.dart, payday_step_envelopes.dart, payday_step_allocation.dart}
    ├── transaction_entry/{transaction_entry_controller.dart, transaction_entry_sheet.dart, receipt_camera_screen.dart}
    ├── dashboard/{dashboard_screen.dart, quick_text_bar.dart, envelope_grid.dart}
    ├── envelopes/{envelope_detail_screen.dart, transfer_envelope_sheet.dart}
    ├── history_recap/activity_recap_screen.dart
    ├── self_reward/self_reward_screen.dart
    └── settings_backup/settings_screen.dart
test/  (mirrors lib/; plus test/app_flow_test.dart and a modified test/core/design_system/neo_catalog_screen_test.dart)
```

---

### Task 1: Pure Domain Helpers (BudgetCalculator, Presets, Draft Mapping, Dashboard Snapshot)

**Files:**
- Modify: `lib/domain/services/budget_calculator.dart`
- Create: `lib/domain/entities/envelope_preset.dart`
- Modify: `lib/domain/entities/transaction_draft.dart`
- Create: `lib/domain/services/dashboard_snapshot_builder.dart`
- Modify: `lib/core/utils/payday_date_utils.dart`
- Test: `test/domain/services/budget_calculator_test.dart` (modify), `test/domain/entities/envelope_preset_test.dart`, `test/domain/entities/domain_entities_test.dart` (modify), `test/domain/services/dashboard_snapshot_builder_test.dart`, `test/core/utils/payday_date_utils_test.dart` (modify)

**Interfaces:**
- Consumes: `EnvelopeSummary`, `EnvelopeBalanceSnapshot`, `EnvelopeType`, `BudgetPeriodEntity`, `AppSettingsEntity`, `TransactionDraft`, `ConfirmedTransactionInput`, `PaydayDateUtils.parseIsoDate`.
- Produces:
  - In `budget_calculator.dart`: `enum AllocationBucket { needs, wants, savings }`; `BudgetCalculator.daysRemaining({required DateTime today, required DateTime periodEndDate}) -> int` (inclusive, clamped `1..366`, `calculateSafeToSpendToday` now calls it); `BudgetCalculator.totalFlexibleRemaining(List<EnvelopeBalanceSnapshot>) -> int` (raw sum over `includeInSafeToSpend`, may be negative; `calculateSafeToSpendToday` now calls it); `BudgetCalculator.unallocatedAmount({required int totalIncome, required Iterable<int> allocations}) -> int`; `BudgetCalculator.splitByWeights({required int total, required List<int> weights}) -> List<int>` (largest-remainder, ties to the earlier index, throws `ArgumentError` on empty/negative/all-zero weights, result always sums to `total`); `BudgetCalculator.allocateByBucketWeights({required int totalIncome, required List<AllocationBucket> envelopeBuckets}) -> List<int>` (50/30/20 over only the buckets present, then equal split inside each bucket, result in input order, sums to `totalIncome`).
  - `class EnvelopePreset { final String name; final EnvelopeType type; final String iconKey; final String colorToken; final bool includeInSafeToSpend; final AllocationBucket bucket; }` and `abstract final class EnvelopePresets { static const List<EnvelopePreset> defaults; }` with exactly: Makan (`expense`, `ic_makan`, `financeFood`, flexible, needs), Jajan (`expense`, `ic_jajan`, `financeSnack`, flexible, wants), Bensin (`expense`, `ic_bensin`, `financeTransport`, flexible, needs), Tagihan (`fixedBill`, `ic_tagihan`, `brandPrimary`, not flexible, needs), Self-Reward (`selfReward`, `ic_self_reward`, `financeReward`, flexible, wants), Tabungan (`savings`, `ic_tabungan`, `financeSavings`, not flexible, savings).
  - `TransactionDraft withEdits({int? totalAmount, String? merchantName, String? envelopeId, CategoryMatchTier? matchTier})` (single-split drafts only; otherwise `DomainValidationException`; the one item takes the new amount, envelope and tier) and `factory ConfirmedTransactionInput.fromDraft({required TransactionDraft draft, required String periodId, required bool didUserConfirmCategory})` (items map to splits one-to-one; `ocrConfidence = draft.confidence` only for `scanReceipt`/`qrisScreenshot`, else `null`; `note = draft.rawNote`).
  - `PaydayDateUtils.periodLabel(DateTime endDate) -> String` using Indonesian month names (`'Desember 2026'`).
  - `class DashboardSnapshot { final String periodId; final String periodLabel; final int daysUntilPayday; final int safeToSpendToday; final int totalFlexibleRemaining; final int streak; final List<EnvelopeSummary> envelopes; final List<EnvelopeSummary> overbudgetEnvelopes; final String? mostStrainedEnvelopeId; final bool isPeriodOverdue; }` and `abstract final class DashboardSnapshotBuilder { static DashboardSnapshot build({required BudgetPeriodEntity period, required List<EnvelopeSummary> envelopes, required AppSettingsEntity settings, required DateTime today}); }` (`totalFlexibleRemaining` is clamped at `0`; `mostStrainedEnvelopeId` is the flexible envelope with the lowest `remaining`, `null` when none is flexible; `isPeriodOverdue` compares date-only `today` against the parsed `endDate`).

- [ ] **Step 1: Write the failing tests**

`budget_calculator_test.dart` additions:
1. `daysRemaining(today: 2026-12-13, periodEndDate: 2026-12-24) == 12`; `today == end -> 1`; `today` after end `-> 1`; the existing Safe-to-Spend tests still pass unchanged.
2. `unallocatedAmount(totalIncome: 5000000, allocations: [1200000, 400000]) == 3400000`, and over-allocation returns a negative number.
3. `splitByWeights(total: 5000000, weights: [50, 30, 20]) == [2500000, 1500000, 1000000]`; `splitByWeights(total: 100, weights: [1, 1, 1]) == [34, 33, 33]`; `splitByWeights(total: 1000, weights: [1]) == [1000]`; empty weights, a negative weight, and all-zero weights throw `ArgumentError`.
4. `allocateByBucketWeights(totalIncome: 5000000, envelopeBuckets: [needs, needs, wants, savings]) == [1250000, 1250000, 1500000, 1000000]`; `(800000, [needs, wants]) == [500000, 300000]`; `(4123457, [needs, wants, savings])` sums to exactly `4123457`.

`envelope_preset_test.dart`: six presets in the order above; names unique after `MerchantNormalizer.normalize`; Tagihan and Tabungan have `includeInSafeToSpend == false`; every `iconKey` resolves through `NeoIconKey.fromStorageKey` to a key whose `storageKey` equals it.

`domain_entities_test.dart` additions: `withEdits(totalAmount: 30000, envelopeId: 'env-b', matchTier: userMemory)` rewrites the single item and the total; `withEdits` on a two-item draft throws `DomainValidationException`; `ConfirmedTransactionInput.fromDraft` maps two items to two splits, sets `ocrConfidence == 0.9` for a `scanReceipt` draft with confidence `0.9`, and `null` for a `quickText` draft.

`payday_date_utils_test.dart` additions: `periodLabel(DateTime(2026, 12, 24)) == 'Desember 2026'`, `periodLabel(DateTime(2027, 2, 24)) == 'Februari 2027'`, and all 12 month names are distinct.

`dashboard_snapshot_builder_test.dart` (spec numbers from the FigCraft dashboard): period ending `2026-12-24`, `today = 2026-12-13`, flexible Makan remaining `820000`, Jajan `80000`, Self-Reward `-30000`, plus non-flexible Tabungan -> `daysUntilPayday == 12`, `safeToSpendToday == 72500`, `totalFlexibleRemaining == 870000`, `overbudgetEnvelopes` is only Self-Reward, `mostStrainedEnvelopeId` is Self-Reward's id, `isPeriodOverdue == false`. Then: every flexible envelope overspent -> `safeToSpendToday == 0` and `totalFlexibleRemaining == 0`; `today = 2026-12-27` -> `isPeriodOverdue == true` and `daysUntilPayday == 1`; no flexible envelope -> `mostStrainedEnvelopeId == null`.

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/domain/services/budget_calculator_test.dart test/domain/entities/envelope_preset_test.dart test/domain/entities/domain_entities_test.dart test/domain/services/dashboard_snapshot_builder_test.dart test/core/utils/payday_date_utils_test.dart`
Expected: FAIL (missing members and files).

- [ ] **Step 3: Implement the signatures above**

Keep `AllocationBucket` in `budget_calculator.dart` (not in `envelope_preset.dart`) so `envelope_entity.dart -> budget_calculator.dart` never forms an import cycle. `splitByWeights` uses the largest-remainder method on integers (`floor = total * w ~/ sum`, then distribute the leftover one rupiah at a time to the largest `total * w % sum`, ties to the lower index). Refactor `calculateSafeToSpendToday` to call `totalFlexibleRemaining` and `daysRemaining` so there is one copy of each formula.

- [ ] **Step 4: Run `flutter analyze` and the five test files**

Run: `flutter analyze && flutter test test/domain test/core/utils`
Expected: PASS (`No issues found!`).

- [ ] **Step 5: Commit**

```powershell
git add lib/domain lib/core/utils/payday_date_utils.dart test/domain test/core/utils/payday_date_utils_test.dart
git commit -m "feat(domain): add allocation helpers, envelope presets, draft mapping, and dashboard snapshot builder"
```

---

### Task 2: Design-System Additions (Nav, Slider, Notice, Empty, Skeleton, Sheet, Token Resolver)

**Files:**
- Create: `lib/core/design_system/components/neo_bottom_nav.dart`, `neo_allocation_slider.dart`, `neo_notice.dart`, `neo_empty_state.dart`, `neo_skeleton.dart`, `neo_bottom_sheet.dart`
- Modify: `lib/core/design_system/theme/neo_theme_extension.dart`, `lib/core/design_system/design_system.dart`
- Test: `test/core/design_system/neo_navigation_and_states_test.dart`, `test/core/design_system/neo_allocation_slider_test.dart`, `test/core/design_system/neo_theme_and_currency_test.dart` (modify)

**Interfaces:**
- Consumes: `NeoSurface`, `NeoPressable`, `NeoScanFab`, `NeoButton`, `NeoIcon`, `NeoIconKey`, `NeoTypography`, `IdrFormatter`.
- Produces:
  - `NeoTheme.accentForToken(String token) -> Color` mapping `brandPrimary`, `financeSafe`, `financeWarning`, `financeOverbudget`, `financeReward`, `financeSavings`, `financeTransport`, `financeFood`, `financeSnack`, `financeAiGlow` to the matching field; unknown tokens return `surfaceMuted`.
  - `NeoBottomNav({required int currentIndex, required ValueChanged<int> onSelect, required VoidCallback onScanTap, required VoidCallback onScanLongPress})`: labels `Home`, `Riwayat`, `Reward`, `Atur` at indexes `0..3` with a center `NeoScanFab`; active tab uses a `brandPrimary` pill; every slot is at least 48dp high.
  - `NeoAllocationSlider({required int value, required int max, required ValueChanged<int> onChanged, int step = 10000, Color? accentColor, required String semanticLabel})`.
  - `NeoNotice({required String message, NeoNoticeTone tone = NeoNoticeTone.info, String? actionLabel, VoidCallback? onAction})` with `enum NeoNoticeTone { info, warning, error }` (`brandPrimary`, `financeWarning`, `financeOverbudget`).
  - `NeoEmptyState({required NeoIconKey icon, required Color accentColor, required String title, required String message, String? actionLabel, VoidCallback? onAction})`.
  - `NeoSkeleton({double? width, required double height})`.
  - `Future<T?> showNeoBottomSheet<T>({required BuildContext context, required WidgetBuilder builder})` and `NeoSheetFrame({required Widget child, String? title})` (rounded top `NeoSurface`, heavy border, drag handle, padded by `MediaQuery.viewInsets.bottom`, scrollable).

- [ ] **Step 1: Write the failing tests**

`neo_theme_and_currency_test.dart`: `accentForToken('financeSnack') == const NeoTheme.standard().financeSnack`, same for `brandPrimary` and `financeOverbudget`, and `accentForToken('nope') == surfaceMuted`.

`neo_navigation_and_states_test.dart`:
1. `NeoBottomNav` renders the 4 labels; tapping `Riwayat` calls `onSelect(1)`, `Atur` calls `onSelect(3)`; tapping and long-pressing the FAB call `onScanTap` and `onScanLongPress`; the FAB renders at `56×56`; every tab hit box is at least `48` high; `currentIndex: 0` paints the `Home` slot with `brandPrimary`.
2. `NeoNotice(tone: error, actionLabel: 'Tambal Pos')` shows the message, paints a `financeOverbudget` border, and the action button fires `onAction` once; without `actionLabel` no button renders.
3. `NeoEmptyState` shows title, message and CTA, and the CTA callback fires; `NeoSkeleton` paints `surfaceMuted` at the requested height.
4. `showNeoBottomSheet` opens a `NeoSheetFrame` and shows its `title`.

`neo_allocation_slider_test.dart`: in a `300`px-wide slider with `max: 1000000`, `step: 10000`, dragging the thumb to the right edge reports exactly `1000000`; tapping the left edge reports `0`; a tap at `dx = 150` reports `500000`; a tap at `dx = 101` snaps to a multiple of `10000`; the semantics node exposes `IdrFormatter.format(value)` as its value and `increase`/`decrease` move by `step` and clamp to `0..max`; with `max: 0` it never calls `onChanged` with a non-zero value.

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/core/design_system`
Expected: FAIL (missing components and `accentForToken`).

- [ ] **Step 3: Implement the components**

Map slider position to amount with integers only: `raw = max * dxPx ~/ widthPx` (both pixel values rounded to `int`), snap to the nearest `step` with `((raw + step ~/ 2) ~/ step) * step`, force `max` when `dxPx >= widthPx`, clamp to `0..max`. Build every surface from `NeoSurface`/`NeoPressable`; the barrier color of `showNeoBottomSheet` comes from `neo.inkPrimary`, and the sheet background from `NeoColors.transparent` (no `Colors.*`). Export all new files from `design_system.dart`.

- [ ] **Step 4: Run `flutter analyze` and the design-system tests**

Run: `flutter analyze && flutter test test/core/design_system test/architecture`
Expected: PASS.

- [ ] **Step 5: Commit**

```powershell
git add lib/core/design_system test/core/design_system
git commit -m "feat(ds): add bottom nav, allocation slider, notice, empty state, skeleton, and bottom sheet"
```

---

### Task 3: Bootstrap, GoRouter Shell & Placeholder Tabs

**Files:**
- Create: `lib/core/bootstrap/app_bootstrap.dart`, `lib/core/router/app_router.dart`, `lib/core/providers/clock_provider.dart`
- Create: `lib/features/shell/app_shell.dart`, `lib/features/history_recap/activity_recap_screen.dart`, `lib/features/self_reward/self_reward_screen.dart`, `lib/features/settings_backup/settings_screen.dart`, `lib/features/transaction_entry/receipt_camera_screen.dart`
- Create (stubs replaced in Tasks 4, 6, 7): `lib/features/onboarding_payday/payday_ritual_screen.dart`, `lib/features/dashboard/dashboard_screen.dart`, `lib/features/envelopes/envelope_detail_screen.dart`
- Modify: `lib/main.dart`, `test/core/design_system/neo_catalog_screen_test.dart`
- Test: `test/core/router/app_router_test.dart`, `test/core/bootstrap/app_bootstrap_test.dart`

**Interfaces:**
- Consumes: `activePeriodStreamProvider`, `appDatabaseProvider`, `merchantDictionaryProvider`, `NeoBottomNav`, `NeoEmptyState`, `NeoCatalogScreen`.
- Produces:
  - `final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);`
  - `abstract final class AppBootstrap { static Future<MerchantDictionary> loadDictionary(AssetBundle bundle); static Future<({AppDatabase db, MerchantDictionary dictionary})> load(); }` (`load` calls `AppDatabase.openDefault()` and `loadDictionary(rootBundle)`).
  - `final appRouterProvider = Provider<GoRouter>`; routes `/payday-setup`, shell branches `/home`, `/history`, `/rewards`, `/settings`, then `/envelopes/:id` and `/scan`, plus `/dev/catalog` only when `kDebugMode`. `initialLocation: '/home'`.
  - Redirect rule: while `activePeriodStreamProvider` is loading return `null`; with data `null` and location not `/payday-setup` -> `/payday-setup`; with a period and location `/payday-setup` -> `/home`. A `refreshListenable` driven by `ref.listen(activePeriodStreamProvider, ...)` re-runs the redirect when the period changes.
  - `AppShell({required StatefulNavigationShell navigationShell})`: `Scaffold` with the branch body and `NeoBottomNav` (`onSelect -> navigationShell.goBranch(i)`, FAB tap `context.push('/scan')`, FAB long-press stays a no-op hook until Task 5).
  - Placeholder screens use `NeoEmptyState` with the `docs/flows.md` §3 copy: Riwayat `"Dompet masih aman terkendali. Yuk catat transaksi pertamamu!"`, Reward `"Kerja keras butuh apresiasi! Mau nabung buat apa?"` (no CTA yet), Atur `"100% tersimpan di HP-mu. Nggak ada server, nggak ada yang ngintip."`, Scan `"Scan struk hadir di pembaruan berikutnya. Sementara itu, catat manual dulu ya."`.
  - `SakuSeruApp` becomes a `ConsumerWidget` returning `MaterialApp.router(routerConfig: ref.watch(appRouterProvider), theme: NeoTheme.lightThemeData())`; `main()` awaits `AppBootstrap.load()` and overrides `appDatabaseProvider` and `merchantDictionaryProvider`.

- [ ] **Step 1: Write the failing tests**

`app_bootstrap_test.dart`: `AppBootstrap.loadDictionary(rootBundle)` returns a `MerchantDictionary` (this proves the asset is declared in `pubspec.yaml`).

`app_router_test.dart` (providers overridden with `Stream.value`; real destination screens are replaced by stubs, so the screens' own providers are overridden to constant values):
1. Active period `null` -> the app lands on `/payday-setup` (stub text visible).
2. Active period present -> lands on `/home`; navigating to `/payday-setup` redirects back to `/home`.
3. Loading (a stream that never emits) -> stays on `/home`, no redirect, no exception.
4. Tapping the `Riwayat`, `Reward`, `Atur` tabs shows each placeholder's title text; tapping `Home` returns to the dashboard stub, and tab state survives switching (branch is preserved).
5. Tapping the FAB pushes `/scan` and shows the Scan placeholder copy.

`neo_catalog_screen_test.dart` (modify): pump `NeoCatalogScreen` inside `MaterialApp(theme: NeoTheme.lightThemeData(), home: ...)` instead of `SakuSeruApp`; keep every assertion.

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/core/router test/core/bootstrap test/core/design_system/neo_catalog_screen_test.dart`
Expected: FAIL (missing router, bootstrap, shell).

- [ ] **Step 3: Implement the signatures above**

Use `StatefulShellRoute.indexedStack` with four `StatefulShellBranch`es. Keep the three stub screens minimal (`NeoEmptyState` titled with the screen's class name); Tasks 4, 6 and 7 overwrite them.

- [ ] **Step 4: Run `flutter analyze` and the full suite**

Run: `flutter analyze && flutter test`
Expected: PASS; the architecture guard still passes for `lib/features/`.

- [ ] **Step 5: Commit**

```powershell
git add lib test
git commit -m "feat(app): bootstrap offline DB, GoRouter shell with active-period guard, and placeholder tabs"
```

---

### Task 4: `PaydayRitualScreen` (3-Step Ritual Gajian)

**Files:**
- Create: `lib/features/onboarding_payday/payday_ritual_controller.dart`, `payday_step_income.dart`, `payday_step_envelopes.dart`, `payday_step_allocation.dart`
- Modify: `lib/features/onboarding_payday/payday_ritual_screen.dart` (replace Task 3 stub)
- Test: `test/features/onboarding_payday/payday_ritual_controller_test.dart`, `test/features/onboarding_payday/payday_ritual_screen_test.dart`

**Interfaces:**
- Consumes: `allocatePaydayUseCaseProvider`, `clockProvider`, `BudgetCalculator.unallocatedAmount / allocateByBucketWeights`, `EnvelopePresets.defaults`, `PaydayDateUtils.periodLabel / currentCycleBounds`, `MerchantNormalizer.normalize`, `AllocatePaydayInput`, `EnvelopeAllocationDraft`, `NeoNumpad`, `NeoNumpadController`, `NeoAllocationSlider`, `NeoPillChip`, `NeoNotice`, `NeoInputShell`.
- Produces:
  - `class RitualEnvelope { final String name; final EnvelopeType type; final String iconKey; final String colorToken; final bool includeInSafeToSpend; final AllocationBucket bucket; final int allocated; }` (with `copyWith`).
  - `class PaydayRitualState { final int step; final String displayName; final int income; final int paydayDay; final List<RitualEnvelope> envelopes; final String? errorMessage; final bool isSubmitting; }`.
  - `final paydayRitualControllerProvider = NotifierProvider.autoDispose<PaydayRitualController, PaydayRitualState>(...)` with methods `setDisplayName(String)`, `setIncome(int)`, `setPaydayDay(int)` (clamped `1..31`), `togglePreset(String name)`, `addCustomEnvelope({required String name, required String iconKey, required String colorToken})` (blank or normalized-duplicate names set `errorMessage`, custom envelopes are `expense`, flexible, `wants`), `removeEnvelope(String name)`, `setAllocation(int index, int amount)`, `applyTemplate()`, `next()`, `back()`, `Future<bool> submit()`; getters `int unallocated` (via `BudgetCalculator.unallocatedAmount`) and `bool canProceed`.
  - Rules: initial state is step `0`, `paydayDay: 25`, income `0`, the six `EnvelopePresets.defaults` pre-selected, and every `allocated == 0`; `canProceed` is `income > 0` at step 0, `envelopes.isNotEmpty` at step 1, `unallocated == 0 && allocated sum > 0` at step 2. `setAllocation` clamps to `[0, current + unallocated]` and, when the remaining headroom after the requested value is smaller than the slider step (`10000`), snaps to the full headroom. `submit` builds `AllocatePaydayInput(displayName, totalIncome, paydayDay, referenceDate: clock(), periodLabel: PaydayDateUtils.periodLabel(endDate of the cycle), envelopes)`; a `DomainValidationException` becomes `errorMessage` and returns `false`; success calls `HapticFeedback.mediumImpact()` and returns `true`.
  - Screen copy: step titles `Gajian & Tanggal`, `Pilih Pos`, `Bagi Amplop`; undistributed label `Sisa Belum Dibagi` via `NeoCurrencyText` (`financeSafe` color at `Rp 0`, `inkPrimary` otherwise; the controller never lets it go negative); template button `Pakai Template 50-30-20`; final CTA `KUNCI ANGGARAN BULAN INI!`; on success `context.go('/home')`.

- [ ] **Step 1: Write the failing tests**

`payday_ritual_controller_test.dart` (`ProviderContainer` with `appDatabaseProvider` -> `AppDatabase.inMemory()`, `merchantDictionaryProvider` -> asset dictionary, `clockProvider` -> fixed `DateTime(2026, 11, 26)`):
1. `canProceed` is false at income `0`, true after `setIncome(5000000)`; at step 1 it is false after removing every envelope.
2. `applyTemplate()` with `Makan, Jajan, Self-Reward, Tabungan` selected and income `5000000` leaves `unallocated == 0` and gives Tabungan (`savings` bucket) `1000000`.
3. Review Focus #1: income `4123457` with the three-bucket selection -> after `applyTemplate()` `unallocated == 0`; then `setAllocation(0, 0)` followed by `setAllocation(0, <current + unallocated - 4000>)` snaps to the full headroom so `unallocated == 0` again.
4. `setAllocation` never lets the sum exceed income (`setAllocation(0, 99999999)` stops at `current + unallocated`).
5. `addCustomEnvelope(name: ' makan ', ...)` is rejected as a duplicate of `Makan`; a blank name is rejected; both set `errorMessage`.
6. `submit()` at step 2 with `unallocated == 0` creates the active period (`periodRepositoryProvider.getActivePeriod()` is non-null, `label == 'Desember 2026'`, `startDate == '2026-11-25'`), stores `defaultPaydayDay` and `displayName` in settings, and returns `true`; a second `submit()` returns `false` with the "periode aktif" message in `errorMessage`.

`payday_ritual_screen_test.dart` (router stub with `/home` showing `'home-reached'`, same overrides):
1. The Next button is disabled at `Rp 0`; typing `5 0 0 0 0 0 0` on the numpad shows `5.000.000` and enables it.
2. Walking all three steps: tap `Lanjut`, keep the presets, tap `Pakai Template 50-30-20`, `Sisa Belum Dibagi` shows `Rp 0`, the CTA `KUNCI ANGGARAN BULAN INI!` is enabled, tapping it lands on `home-reached`.
3. With a leftover undistributed amount the CTA is disabled and the label shows the amount.
4. A rejected submit shows a `NeoNotice` error with the use-case message and stays on step 3.

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/features/onboarding_payday`
Expected: FAIL.

- [ ] **Step 3: Implement the controller and screens**

All income, allocation, and template numbers come from `BudgetCalculator`; the controller never adds money itself. The numpad edits income through one `NeoNumpadController` listener that calls `setIncome`. Slider `max` for row `i` is `allocated[i] + unallocated`.

- [ ] **Step 4: Run `flutter analyze` and the feature tests**

Run: `flutter analyze && flutter test test/features/onboarding_payday test/architecture`
Expected: PASS.

- [ ] **Step 5: Commit**

```powershell
git add lib/features/onboarding_payday test/features/onboarding_payday
git commit -m "feat(onboarding): add 3-step PaydayRitualScreen with template allocation"
```

---

### Task 5: Unified Confirmation Sheet & Undo Toast

**Files:**
- Create: `lib/core/providers/app_toast_provider.dart`, `lib/features/transaction_entry/transaction_entry_controller.dart`, `lib/features/transaction_entry/transaction_entry_sheet.dart`, `lib/features/shell/app_toast_host.dart`
- Modify: `lib/features/shell/app_shell.dart` (host + FAB long-press), `lib/features/transaction_entry/receipt_camera_screen.dart` ("Catat Manual" button)
- Test: `test/features/transaction_entry/transaction_entry_controller_test.dart`, `test/features/transaction_entry/transaction_entry_sheet_test.dart`, `test/features/shell/app_toast_host_test.dart`

**Interfaces:**
- Consumes: `activePeriodStreamProvider`, `activeEnvelopesStreamProvider`, `manualFormAdapterProvider`, `recordTransactionUseCaseProvider`, `merchantRuleRepositoryProvider`, `TransactionDraft.withEdits`, `ConfirmedTransactionInput.fromDraft`, `ManualEntryPayload`, `NeoToast`, `showNeoBottomSheet`, `NeoSheetFrame`, `NeoNumpad`, `NeoPillChip`, `NeoNotice`, `NeoButton`.
- Produces:
  - `class AppToastState { final int id; final String message; final String? undoTransactionId; }` and `final appToastProvider = NotifierProvider<AppToastController, AppToastState?>(...)` with `showUndoable({required String message, required String transactionId})`, `showInfo(String message)`, `dismiss()`; each call increments `id`.
  - `class TransactionEntryState { final InputSource source; final int amount; final String merchantName; final String? envelopeId; final CategoryMatchTier? matchTier; final double confidence; final bool didUserConfirmCategory; final bool isSaving; final String? errorMessage; final TransactionDraft? seedDraft; }` and `final transactionEntryControllerProvider = NotifierProvider.autoDispose<TransactionEntryController, TransactionEntryState>(...)` with `beginManual()`, `beginFromDraft(TransactionDraft draft)`, `setAmount(int)`, `setMerchant(String)`, `selectEnvelope(String id)` (sets `didUserConfirmCategory = true`), `Future<String?> save()` returning the transaction id or `null` on failure.
  - `save()` rules: ignored while `isSaving`; `source == manual` goes through `manualFormAdapterProvider.parse(ManualEntryPayload(...), envelopes)`; other sources use `seedDraft.withEdits(...)`; both then use `ConfirmedTransactionInput.fromDraft(draft, periodId: activePeriod.id, didUserConfirmCategory: state.didUserConfirmCategory)` and `RecordTransactionUseCase.execute`; a `DomainValidationException` or `LedgerIntegrityException` becomes `errorMessage`. Manual mode preselects the first envelope without setting `didUserConfirmCategory`.
  - `TransactionEntrySheet.show(BuildContext context, WidgetRef ref, {TransactionDraft? draft})` opens `showNeoBottomSheet`; shows merchant `NeoInputShell`, amount `NeoCurrencyText` (hero), `NeoNumpad` (visible in manual mode, behind an `Edit` button for drafts), a chip row of the active envelopes (`NeoPillChip`, the auto-guessed chip carries `showAiSparkle` while `didUserConfirmCategory == false` and `matchTier != userMemory`), a `NeoNotice(tone: warning, message: "Cek angkanya ya, struk agak kurang jelas")` when the draft source is `scanReceipt`/`qrisScreenshot` and `0.60 <= confidence < 0.85`, and the CTA `SIMPAN & POTONG POS` (disabled while `amount == 0` or `isSaving`, with a crimson validation line at `Rp 0`). On success it closes and calls `appToastProvider.showUndoable(message: '${IdrFormatter.format(amount)} dipotong dari ${envelope name}', transactionId: id)`.
  - `AppToastHost` overlays `NeoToast` (keyed by `AppToastState.id`) above the nav bar; `onUndo` calls `RecordTransactionUseCase.undoTransaction`, a `DomainValidationException` is shown via `showInfo(message)`; `onDismissed` calls `dismiss()`; `showInfo` toasts have no Undo button. Wire `NeoBottomNav.onScanLongPress` to `TransactionEntrySheet.show(...)`.

- [ ] **Step 1: Write the failing tests**

`transaction_entry_controller_test.dart` (in-memory DB, a period allocated with `Makan`, `Jajan`, `Bensin`; actual use cases, no streams listened):
1. `beginManual()` preselects the first envelope, `didUserConfirmCategory == false`; `save()` at amount `0` returns `null` with a Rupiah validation message and writes nothing.
2. Review Focus #2: `beginManual()`, `setMerchant('Kopi Kenangan')`, `setAmount(28000)`, `save()` without `selectEnvelope` stores the transaction and `merchantRuleRepository.findByNormalizedMerchant('kopi kenangan')` is `null`; repeating with `selectEnvelope(<Jajan id>)` creates the rule with `preferredEnvelopeName == 'Jajan'`.
3. `beginFromDraft(quickTextDraft)` keeps `source == quickText` in the saved transaction, and `setAmount(35000)` changes both the total and the single split.
4. Review Focus #3: calling `save()` twice without awaiting between them produces exactly one transaction row for the period.
5. A period that is already closed (`closeRollover` executed first) returns `null` with the use-case's period message in `errorMessage`.

`transaction_entry_sheet_test.dart` (providers overridden with constants and a fake `RecordTransactionUseCase` provider override that records its input): the manual sheet opens on `Rp 0` with the first chip selected and `SIMPAN & POTONG POS` disabled; typing `2 8 0 0 0` on the numpad enables it; tapping `Jajan` marks it selected; a scan draft with confidence `0.70` shows the "Cek angkanya ya, struk agak kurang jelas" notice and a quick-text draft does not; tapping the CTA closes the sheet and sets `appToastProvider` to the dipotong message.

`app_toast_host_test.dart`: an undoable toast shows its message and the `UNDO` button; `tester.pump(const Duration(seconds: 4))` removes it; tapping `UNDO` calls `undoTransaction` with the id and removes the toast; an undo that throws `DomainValidationException` replaces it with an info toast showing the message and no `UNDO` button; a second toast replaces the first (new key restarts the 4-second timer); the toast's bottom edge sits above the bottom nav's top edge (FigCraft Review Focus #5).

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/features/transaction_entry test/features/shell`
Expected: FAIL.

- [ ] **Step 3: Implement the controller, sheet, toast provider and host**

Keep the draft-to-input mapping in `ConfirmedTransactionInput.fromDraft` (Task 1); the controller must not construct `ConfirmedSplitInput` itself.

- [ ] **Step 4: Run `flutter analyze` and the feature tests**

Run: `flutter analyze && flutter test test/features test/architecture`
Expected: PASS.

- [ ] **Step 5: Commit**

```powershell
git add lib/core/providers/app_toast_provider.dart lib/features test/features
git commit -m "feat(entry): add unified NeoConfirmationSheet flow with 4-second undo toast"
```

---

### Task 6: `DashboardScreen` (Hero, Quick Text Bar, Envelope Grid)

**Files:**
- Create: `lib/core/providers/presentation_providers.dart`, `lib/features/dashboard/quick_text_bar.dart`, `lib/features/dashboard/envelope_grid.dart`
- Modify: `lib/features/dashboard/dashboard_screen.dart` (replace Task 3 stub)
- Test: `test/core/providers/presentation_providers_test.dart`, `test/features/dashboard/dashboard_screen_test.dart`

**Interfaces:**
- Consumes: `activePeriodStreamProvider`, `activeEnvelopesStreamProvider`, `appSettingsStreamProvider`, `clockProvider`, `DashboardSnapshotBuilder`, `quickTextAdapterProvider`, `TransactionEntrySheet.show`, `NeoSafeToSpendCard`, `NeoFolderCard`, `NeoInputShell`, `NeoNotice`, `NeoEmptyState`, `NeoSkeleton`, `NeoTheme.accentForToken`, `NeoIconKey.fromStorageKey`.
- Produces:
  - `final dashboardSnapshotProvider = Provider<AsyncValue<DashboardSnapshot?>>`: error if any source errors, loading if any source is loading, otherwise data (`null` when there is no active period) built by `DashboardSnapshotBuilder.build(..., today: ref.watch(clockProvider)())`.
  - `DashboardScreen` states (`docs/flows.md` §3): loading -> `NeoSkeleton` grid; error -> `NeoNotice(error)` with action `Muat Ulang Database Lokal` that invalidates the three stream providers; no period -> Sun Yellow `NeoEmptyState` `"Gajian udah masuk? Yuk bagi ke amplop!"` with CTA to `/payday-setup`; data -> header `Halo, {displayName}!`, `NeoSafeToSpendCard`, `QuickTextBar`, section `Pos Bulan Ini`, `EnvelopeGrid`.
  - Extra notices: when `overbudgetEnvelopes` is non-empty, a `NeoNotice(error)` `"Ups, pos {name} kelewatan {Rp}. Tenang, bisa ditambal dari pos lain kok."` with action `Tambal Pos` -> `context.push('/envelopes/{id}')`; when `isPeriodOverdue`, a `NeoNotice(info)` `"Periode ini sudah melewati tanggal gajian berikutnya."` (no CTA until Milestone 5); when `safeToSpendToday == 0` and `mostStrainedEnvelopeId != null`, the hero is followed by a `NeoButton(secondary)` `Atur Ulang Pos` -> `/envelopes/{mostStrainedEnvelopeId}`.
  - `QuickTextBar({super.key})` (`ConsumerStatefulWidget`): `NeoInputShell` with a bolt icon and hint `Ketik cepat: "bensin 30k"`; on submit it calls `quickTextAdapterProvider.parse(text, currentEnvelopes)`, opens `TransactionEntrySheet.show(..., draft: draft)` and clears the field; a `DomainValidationException` is shown as the shell's `errorText`.
  - `EnvelopeGrid({required List<EnvelopeSummary> envelopes})`: two columns with a 12dp gap using `NeoFolderCard(accentColor: neo.accentForToken(colorToken), icon: NeoIconKey.fromStorageKey(iconKey), onTap: () => context.push('/envelopes/${id}'))`; `+ Pos` is not rendered (editing pos is Milestone 5).

- [ ] **Step 1: Write the failing tests**

`presentation_providers_test.dart` (stream providers overridden with `Stream.value`, an active `container.listen` held): data case equals the Task 1 FigCraft numbers (`safeToSpendToday == 72500`); a `null` period yields `AsyncData(null)`; a stream that errors yields `AsyncError`; a stream that has not emitted yields `AsyncLoading`.

`dashboard_screen_test.dart` (390×844 surface):
1. Data state shows `Halo, Budi!`, `Rp`, `72.500`, `12 hari menuju gajian`, and six `NeoFolderCard`s with zero overflow (`tester.takeException()` is null), including the 9-digit `1.500.000` Tabungan card and the `JEBOL` Self-Reward card.
2. The overbudget notice names the pos and shows `Tambal Pos`; tapping it pushes `/envelopes/<id>` (router stub); tapping a folder card pushes its envelope route.
3. No period shows `"Gajian udah masuk? Yuk bagi ke amplop!"`; tapping its CTA reaches `/payday-setup`.
4. Loading shows skeleton blocks and no folder cards; error shows `Muat Ulang Database Lokal` and tapping it re-subscribes (provider re-read count increases).
5. Review Focus #4: an overdue snapshot shows the `"Periode ini sudah melewati..."` notice and `1 hari menuju gajian`, never a negative or zero count.
6. Safe-to-Spend `0` (every flexible envelope overspent) shows the Coral Pink hero, `REHAT DULU HARI INI`, and `Atur Ulang Pos` routing to the most strained envelope.
7. Quick text: typing `kopi` and submitting shows the adapter's validation message under the field and opens no sheet; typing `pertalite 30rb` opens the confirmation sheet seeded with merchant `pertalite`, amount `30.000`, and the `Bensin` chip selected.

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/core/providers/presentation_providers_test.dart test/features/dashboard`
Expected: FAIL.

- [ ] **Step 3: Implement the providers and screen**

The screen reads only `DashboardSnapshot`; it never calls `BudgetCalculator` directly except through `NeoFolderCard`/`NeoSafeToSpendCard`, which already delegate.

- [ ] **Step 4: Run `flutter analyze` and the feature tests**

Run: `flutter analyze && flutter test test/core test/features test/architecture`
Expected: PASS.

- [ ] **Step 5: Commit**

```powershell
git add lib/core/providers/presentation_providers.dart lib/features/dashboard test/core/providers test/features/dashboard
git commit -m "feat(dashboard): add reactive DashboardScreen with Safe-to-Spend hero, quick text bar, and envelope grid"
```

---

### Task 7: `EnvelopeDetailScreen` & `TransferEnvelopeSheet` (Overbudget Rescue)

**Files:**
- Modify: `lib/core/providers/presentation_providers.dart` (add envelope providers)
- Modify: `lib/features/envelopes/envelope_detail_screen.dart` (replace Task 3 stub)
- Create: `lib/features/envelopes/transfer_envelope_sheet.dart`
- Test: `test/features/envelopes/envelope_detail_screen_test.dart`, `test/features/envelopes/transfer_envelope_sheet_test.dart`

**Interfaces:**
- Consumes: `activeEnvelopesStreamProvider`, `transactionRepositoryProvider`, `transferEnvelopeUseCaseProvider`, `activePeriodStreamProvider`, `appToastProvider`, `NeoFolderCard`, `NeoNotice`, `NeoNumpad`, `NeoPillChip`, `NeoCurrencyText`, `showNeoBottomSheet`.
- Produces:
  - `final envelopeSummaryProvider = Provider.family<AsyncValue<EnvelopeSummary?>, String>` (derived from the active envelopes stream; `null` when the id is absent) and `final envelopeTransactionsProvider = StreamProvider.family<List<TransactionWithSplits>, String>` (`transactionRepositoryProvider.watchByEnvelope(id)`).
  - `EnvelopeDetailScreen({required String envelopeId})`: back button, `NeoFolderCard`, a stats block (`Alokasi`, `Pinjaman antar pos` as a signed `NeoCurrencyText(showPlusSign: true)` from `rolloverInAmount`, `Terpakai`), a `NeoButton(secondary)` `Pinjam dari Pos Lain`, and a transaction list (`NeoSurface` rows: merchant, source label, time, amount). `expense` rows show a negative `NeoCurrencyText`; `envelopeTransfer` rows show a positive amount with the `ic_transfer_envelope` icon and expose no Undo. When `health == overbudget` a `NeoNotice(error)` `"Ups, pos {name} kelewatan {Rp}. Tenang, bisa ditambal dari pos lain kok."` with action `Tambal Pos` opens the sheet with the deficit prefilled. Empty list -> `NeoEmptyState` `"Belum ada transaksi di pos ini."`; missing envelope id -> `NeoEmptyState` with a back CTA.
  - `TransferEnvelopeSheet.show(BuildContext context, WidgetRef ref, {required String toEnvelopeId, int suggestedAmount = 0})`: source chips for every other envelope with `remaining > 0` (showing each remaining via `NeoCurrencyText`), a `NeoNumpad` prefilled with `suggestedAmount`, CTA `PINDAHKAN SALDO` (disabled unless a source is chosen and `0 < amount <= source.remaining`), inline `NeoNotice(error)` for use-case rejections. Success calls `TransferEnvelopeUseCase.execute(periodId, fromEnvelopeId, toEnvelopeId, amount)`, closes, and shows `appToastProvider.showInfo('${IdrFormatter.format(amount)} dipindahkan dari {from} ke {to}')`. If no envelope has surplus the sheet shows `NeoEmptyState` `"Belum ada pos dengan sisa saldo untuk dipinjam."`.

- [ ] **Step 1: Write the failing tests**

`envelope_detail_screen_test.dart`:
1. Healthy Makan (`1.200.000` allocated, `60.000` rollover, `440.000` spent) shows `65%`, `Rp 820.000`, and no rescue notice.
2. Overbudget Jajan (`-15.000`) shows `JEBOL`, `−Rp 15.000`, the rescue notice, and tapping `Tambal Pos` opens the sheet with the numpad showing `15.000`.
3. Review Focus #5: a source envelope with `rolloverInAmount: -15000` shows the `Pinjaman antar pos` line as `−Rp 15.000`; a destination with `+15000` shows `+Rp 15.000`.
4. An `envelopeTransfer` row renders its `+` amount and no Undo affordance; an `expense` row renders `−Rp 28.000`.
5. Empty list and unknown id show their empty states.

`transfer_envelope_sheet_test.dart` (in-memory DB through the real `transferEnvelopeUseCaseProvider`, read without live streams): picking `Makan` and tapping `PINDAHKAN SALDO` with `15000` moves `Jajan` to `remaining == 0` and `Makan` down by exactly `15000`, and sets an info toast; an amount above the source's remaining disables the CTA; selecting no source disables it; a closed period shows the use-case message in the `NeoNotice`; no surplus pos shows the empty state.

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/features/envelopes`
Expected: FAIL.

- [ ] **Step 3: Implement the providers, screen and sheet**

Use `neo.accentForToken` and `NeoIconKey.fromStorageKey` for every envelope accent; amounts only via `NeoCurrencyText`.

- [ ] **Step 4: Run `flutter analyze` and the feature tests**

Run: `flutter analyze && flutter test test/features test/architecture`
Expected: PASS.

- [ ] **Step 5: Commit**

```powershell
git add lib/core/providers/presentation_providers.dart lib/features/envelopes test/features/envelopes
git commit -m "feat(envelopes): add EnvelopeDetailScreen and TransferEnvelopeSheet overbudget rescue"
```

---

### Task 8: Architecture Guards, End-to-End Flow & Milestone Verification

**Files:**
- Modify: `test/architecture/coding_rules_guard_test.dart`, `docs/roadmap.md`
- Create: `test/app_flow_test.dart`

**Interfaces:**
- Consumes: everything above; `SakuSeruApp`, `appDatabaseProvider`, `merchantDictionaryProvider`.
- Produces: guard tests plus one live end-to-end test.

- [ ] **Step 1: Write the failing guard additions and end-to-end test**

`coding_rules_guard_test.dart` additions:
1. `lib/features/` files do not import `package:drift/`, `drift_*_repository.dart`, `app_database.dart`, or `package:flutter/material.dart`.
2. No file in `lib/features/` or `lib/core/design_system/` mentions `double` next to a money identifier (`amount`, `income`, `allocated`, `remaining`) in an arithmetic expression: the scan flags `\b(amount|income|allocated|remaining)\w*\s*[*/]\s*\d*\.\d` and `toDouble()` on those identifiers.
3. `lib/features/` never calls `.saveTransactionAtomic(`, `.transferRolloverAtomic(`, `.createPeriodWithEnvelopesAtomic(` (writes go through use cases only).

`test/app_flow_test.dart` (real `AppDatabase.inMemory()` with live streams, inside `tester.runAsync`; viewport 390×844; clock override fixed at `DateTime(2026, 11, 26, 14, 20)`): launch `SakuSeruApp` -> lands on the ritual -> enter `5000000`, keep presets, apply the template -> `KUNCI ANGGARAN BULAN INI!` -> dashboard shows `Halo, ...`, Safe-to-Spend and six cards -> type `kopi kenangan 28rb` in the quick bar -> sheet opens with `Jajan` guessed -> tap the CTA -> toast shows `dipotong dari Jajan` -> tap `UNDO` -> the Jajan card returns to its full amount -> open the Jajan detail, push it overbudget with a manual `500.000` entry, tap `Tambal Pos`, pick `Makan`, and confirm -> Jajan shows `Rp 0` remaining and Makan dropped by exactly the deficit. If a pending-timer assertion appears, replace the tree with `SizedBox()` and `await tester.runAsync(() => Future<void>.delayed(Duration.zero))` before the test ends.

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/architecture test/app_flow_test.dart`
Expected: FAIL (new guards or the flow expose any gap; fix only the production code that is wrong, never weaken an assertion).

- [ ] **Step 3: Close any gaps the end-to-end test reveals**

Fix in the owning file from Tasks 1–7; add a regression assertion in that task's test file when the gap was a logic bug.

- [ ] **Step 4: Run the full verification suite and a manual smoke check**

Run: `flutter analyze && flutter test`
Expected: `No issues found!` and 100% of Milestone 1–3 tests pass.
Then run `flutter run` on an available device or emulator, complete one full loop (ritual, quick text, undo, rescue) in Airplane Mode, and restart the app once to confirm the data persisted (this also covers the physical `AppDatabase.openDefault()` path deferred from Milestone 2). If no device is available, record that the smoke check is unverified instead of claiming it passed.

- [ ] **Step 5: Tick the roadmap and commit**

Mark the five Milestone 3 checkboxes in `docs/roadmap.md` as done (`GoRouter`, `PaydayRitualScreen`, `DashboardScreen`, `EnvelopeDetailScreen` + `TransferEnvelopeSheet`, `NeoConfirmationSheet`).

```powershell
git add test docs/roadmap.md
git commit -m "test(app): add architecture guards and end-to-end budget loop for Milestone 3"
```

---

## Self-Review

- **Spec coverage:** GoRouter 4 tabs + FAB + modal routes (Task 3); `PaydayRitualScreen` 3 steps with 100% allocation (Task 4); Dashboard hero + streak badge + `QuickTextBar` + reactive 2-column grid (Tasks 5–6); `EnvelopeDetailScreen` + `TransferEnvelopeSheet` (Task 7); `NeoConfirmationSheet` manual + numpad + 1-tap chip + `NeoToast` Undo (Task 5). `docs/flows.md` §3 states: Dashboard empty/loading/error/zero-Safe-to-Spend (Task 6), Confirmation sheet zero amount and `0.60–0.84` confidence (Task 5), Riwayat/Reward empty copy (Task 3). Flow A, B (Quick Text and Manual doors), C covered; Flow D and E are Milestone 5.
- **Gaps recorded, not hidden:** confetti, rollover banner CTA, edit allocation, split UI, AppLock, real History/Reward/Settings are listed under Out of Scope with their milestone.
- **Type consistency:** `AllocationBucket`, `EnvelopePreset`, `DashboardSnapshot`, `ConfirmedTransactionInput.fromDraft`, `TransactionDraft.withEdits`, `NeoNoticeTone`, `AppToastState`, `accentForToken` are defined in Tasks 1–2 and used with the same names in Tasks 3–8.
- **Anti-double-function:** one `daysRemaining` and one `totalFlexibleRemaining` in `BudgetCalculator`; one draft-to-input mapper; one toast host; one token-to-color resolver; Task 8 guards make bypassing the use cases a test failure.
- **Proportion:** the plan names signatures, values and assertions and leaves widget bodies to the implementer.
