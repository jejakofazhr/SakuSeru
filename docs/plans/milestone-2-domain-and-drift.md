# SakuSeru Milestone 2 — Domain Layer, Drift SQLite & Single-Door UseCases Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build and test the 100% offline SakuSeru financial brain and local SQLite persistence layer — domain entities, abstract contracts, `MerchantNormalizer`, `LocalQuickTextParser`, 3-Tier `CategoryResolver`, `StreakEngine`, Drift SQLite schema/repositories, `QuickTextAdapter` / `ManualFormAdapter`, Single-Door UseCases, and Riverpod DI providers.

**Architecture:** Pure Dart domain entities, services, and use cases live under `lib/domain/` with zero dependency on Flutter widgets or Drift (`docs/architecture.md` §1–§4). All transaction inputs produce a uniform `TransactionDraft` via `IInputAdapter` and persist exclusively through `RecordTransactionUseCase` into atomic Drift SQLite transactions (`lib/data/`), while envelope balances aggregate only active `expense` splits (`deleted_at IS NULL`) and feed Milestone 1's `BudgetCalculator`.

**Tech Stack:** Dart `^3.14.0` / Flutter `3.50.1`, `drift: ^2.35.4` + `drift_dev: ^2.35.3` + `build_runner: ^2.17.1` (`NativeDatabase.memory()` for tests), `flutter_riverpod: ^3.5.0`, `uuid: ^4.6.0`, `path_provider: ^2.1.6`, `path: ^1.9.1`, `flutter_test`.

**Spec:**
- Architecture & Single-Door Contracts: `docs/architecture.md`
- Local SQLite Schema, Indexes & Formulas: `docs/database.md`
- Local Quick Parser & 3-Tier `CategoryResolver`: `docs/ocr-pipeline.md` (§4–§5) + `assets/data/id_merchant_dict.json`
- Guardrails & Naming Rules: `docs/coding-rules.md`
- Milestone Checklist: `docs/roadmap.md` (§Milestone 2)

---

## Global Constraints

- **100% Offline & Pure Domain Boundary:** Zero network/cloud packages; `lib/domain/` must never import `package:drift/...`, `package:flutter/material.dart`, or `package:material_ui/...`.
- **Integer Rupiah Only:** Every money field in Dart (`int`) and SQLite (`INTEGER`) stores full Rupiah without decimals. `double` is forbidden for monetary math (`LocalQuickTextParser` must parse `"22.5rb"` and `"1,25jt"` using integer digit arithmetic, never `double * 1000`).
- **Single Transaction Entry Door:** All transaction persistence goes through `RecordTransactionUseCase.execute(ConfirmedTransactionInput)`. Direct DAO/repository writes from UI or adapters are forbidden.
- **Cross-Period Merchant Memory (`preferred_envelope_name`):** Per `docs/database.md` §2.F, `merchant_category_rules` stores `preferred_envelope_name` (not `envelope_id`) because every new payday period generates fresh `envelopes.id` UUIDs. `RecordTransactionUseCase` resolves the split's envelope name and stores it; `CategoryResolver` Tier 1 matches `preferred_envelope_name` case-insensitively against active period envelopes and falls through to Tier 2 if that envelope does not exist in the active period.
- **Soft Delete Only (`deleted_at`):** Never issue hard `DELETE FROM` on `transactions`, `transaction_splits`, `envelopes`, `budget_periods`, or `reward_goals`; `softDeleteTransaction` and `restoreTransaction` toggle `deleted_at` atomically on both `transactions` and child `transaction_splits` to power the 4-second `NeoToast` `UNDO`.
- **Reuse Milestone 1 Utilities:** Always delegate calendar clamping/ISO dates to `PaydayDateUtils` (`lib/core/utils/payday_date_utils.dart`) and balance/ratio/health/Safe-to-Spend math to `BudgetCalculator` (`lib/domain/services/budget_calculator.dart`).

## Review Focus

1. **Zero Double-Deduction on `envelope_transfer` (`rollover_in_amount` vs `transaction_splits`):** Per `docs/database.md` §2.C & §5.A ($S_i = (A_i + R_i) - \sum E_{i,k}$), `TransferEnvelopeUseCase` shifts `rollover_in_amount` (`-amount` on source, `+amount` on destination) AND writes an audit `transactions` row with `tx_type = 'envelope_transfer'`. `DriftEnvelopeRepository.watchSummariesByPeriod` must sum `transaction_splits` **only** where `transactions.tx_type = 'expense'` (and `deleted_at IS NULL`), never counting `envelope_transfer` splits as spent. Task 5 and Task 7 test this explicitly.
2. **Indonesian Dot/Comma Ambiguity & Brand-Dot Preservation (`Rp 35.000` vs `22.5rb` vs `by.u 50rb`):** In Indonesia, `"35.000"` without a multiplier suffix means thirty-five thousand (`35000`), whereas `"22.5rb"` or `"1,25jt"` uses `.`/`,` as a fractional multiplier (`22500`, `1250000`), and brands like `"by.u"` or `"roti o"` contain dots/single letters that `LocalQuickTextParser` and `MerchantNormalizer` must not mangle. Task 2 pins all four cases.
3. **Stale Learned Rule Across Payday Periods (`preferred_envelope_name` Missing in New Period):** If a user previously mapped `"kopi kenangan"` to custom envelope `"Ngopi Kantor"` in Period 1, then in Period 2 renamed/removed `"Ngopi Kantor"` in favor of `"Jajan"`, Tier 1 must not crash or return a dangling ID — it must fall through cleanly to Tier 2 (`id_merchant_dict.json` -> `"Jajan"`). Task 3 pins this fallthrough.
4. **Streak Idempotency, Backdated Receipts & Weekly Freeze Reset (`StreakEngine`):** Logging 3 receipts on the same local date must increment `currentStreak` only once; logging a backdated receipt from 3 days ago when today is already logged must not regress `lastLoggedDate` or `currentStreak`; missing 1 calendar day (`gap == 2` days between `YYYY-MM-DD` dates) consumes `streakFreezesLeft` (`1 -> 0`) while keeping the streak alive, and entering a new ISO week (`YYYY-Www`) replenishes `streakFreezesLeft` back to `1`. Task 3 pins all four cases.
5. **Atomic Soft-Delete & 4-Second `UNDO` Restoration on Multi-Split Transactions:** Soft-deleting (undoing) a split receipt must hide its spend from **all** affected envelopes immediately, and calling `restoreTransaction` must restore both the parent `transactions` row and all child `transaction_splits` atomically inside `db.transaction(...)`. Task 5 and Task 7 pin both directions.

---

## File Structure (Milestone 2)

```text
lib/
├── core/
│   ├── errors/
│   │   └── app_exception.dart                                 # Modify: add DomainValidationException subtype
│   ├── utils/
│   │   └── merchant_normalizer.dart                           # Create: deterministic lowercase merchant normalizer
│   └── providers/
│       └── domain_providers.dart                              # Create: Riverpod DI graph (DB, Repos, Services, Adapters, UseCases)
├── domain/
│   ├── entities/
│   │   ├── app_settings_entity.dart                           # Create: singleton settings & streak state entity
│   │   ├── budget_period_entity.dart                          # Create: payday period cycle entity
│   │   ├── envelope_entity.dart                               # Create: EnvelopeType, EnvelopeEntity, EnvelopeSummary
│   │   ├── transaction_entity.dart                            # Create: TransactionType, InputSource, TransactionEntity,Split, WithSplits
│   │   ├── transaction_draft.dart                             # Create: CategoryMatchTier, DraftSplitItem, TransactionDraft, ConfirmedTransactionInput
│   │   ├── merchant_rule_entity.dart                          # Create: learned merchant->envelopeName rule entity
│   │   ├── reward_goal_entity.dart                            # Create: self-reward savings goal entity
│   │   └── receipt_extraction.dart                            # Create: ExtractedLineItem, RawReceiptExtraction, RestoreSummary
│   ├── contracts/
│   │   ├── i_input_adapter.dart                               # Create: IInputAdapter<TPayload>
│   │   ├── i_receipt_extractor.dart                           # Create: IReceiptExtractor & IImagePreprocessor
│   │   ├── i_settings_repository.dart                         # Create: ISettingsRepository
│   │   ├── i_period_repository.dart                           # Create: IPeriodRepository
│   │   ├── i_envelope_repository.dart                         # Create: IEnvelopeRepository
│   │   ├── i_transaction_repository.dart                      # Create: ITransactionRepository
│   │   ├── i_merchant_rule_repository.dart                    # Create: IMerchantRuleRepository
│   │   ├── i_reward_goal_repository.dart                      # Create: IRewardGoalRepository
│   │   └── i_backup_service.dart                              # Create: IBackupService
│   ├── services/
│   │   ├── local_quick_text_parser.dart                       # Create: <20ms integer Indonesian quick-entry parser
│   │   ├── category_resolver.dart                             # Create: MerchantDictionary + 3-Tier CategoryResolver
│   │   └── streak_engine.dart                                 # Create: pure daily streak + weekly freeze calculator
│   └── usecases/
│       ├── allocate_payday_usecase.dart                       # Create: atomic period + envelopes + settings setup
│       ├── record_transaction_usecase.dart                    # Create: SINGLE transaction write/undo/restore door
│       ├── transfer_envelope_usecase.dart                     # Create: atomic envelope rollover transfer + audit tx
│       └── close_period_rollover_usecase.dart                 # Create: close cycle & roll surplus into reward/savings
└── data/
    ├── local/
    │   ├── tables/
    │   │   └── sakuseru_tables.dart                           # Create: 7 Drift table definitions matching docs/database.md
    │   ├── app_database.dart                                  # Create: @DriftDatabase, FK pragma, 4 partial indexes, seed
    │   └── app_database.g.dart                                # Generated by build_runner
    ├── repositories/
    │   ├── drift_settings_repository.dart                     # Create: ISettingsRepository impl
    │   ├── drift_period_repository.dart                       # Create: IPeriodRepository impl
    │   ├── drift_envelope_repository.dart                     # Create: IEnvelopeRepository impl (reactive summaries)
    │   ├── drift_transaction_repository.dart                  # Create: ITransactionRepository impl (atomic save/softDelete/restore)
    │   ├── drift_merchant_rule_repository.dart                # Create: IMerchantRuleRepository impl (upsert + match_count)
    │   └── drift_reward_goal_repository.dart                  # Create: IRewardGoalRepository impl
    └── adapters/
        ├── quick_text_adapter.dart                            # Create: IInputAdapter<String>
        └── manual_form_adapter.dart                           # Create: IInputAdapter<ManualEntryPayload>
test/
├── core/
│   ├── utils/
│   │   └── merchant_normalizer_test.dart
│   └── providers/
│       └── domain_providers_test.dart
├── domain/
│   ├── entities/
│   │   └── domain_entities_test.dart
│   ├── services/
│   │   ├── local_quick_text_parser_test.dart
│   │   ├── category_resolver_test.dart
│   │   └── streak_engine_test.dart
│   └── usecases/
│       └── sakuseru_usecases_test.dart
├── data/
│   ├── local/
│   │   └── app_database_test.dart
│   ├── repositories/
│   │   └── drift_repositories_test.dart
│   └── adapters/
│       └── input_adapters_test.dart
└── architecture/
    └── coding_rules_guard_test.dart                           # Modify: add domain-purity & Material Card/Chip/Colors guards
```

---

### Task 1: Pure Domain Entities, DTOs & Abstract Contracts

**Files:**
- Modify: `lib/core/errors/app_exception.dart`
- Create: `lib/domain/entities/app_settings_entity.dart`
- Create: `lib/domain/entities/budget_period_entity.dart`
- Create: `lib/domain/entities/envelope_entity.dart`
- Create: `lib/domain/entities/transaction_entity.dart`
- Create: `lib/domain/entities/transaction_draft.dart`
- Create: `lib/domain/entities/merchant_rule_entity.dart`
- Create: `lib/domain/entities/reward_goal_entity.dart`
- Create: `lib/domain/entities/receipt_extraction.dart`
- Create: `lib/domain/contracts/i_input_adapter.dart`
- Create: `lib/domain/contracts/i_receipt_extractor.dart`
- Create: `lib/domain/contracts/i_settings_repository.dart`
- Create: `lib/domain/contracts/i_period_repository.dart`
- Create: `lib/domain/contracts/i_envelope_repository.dart`
- Create: `lib/domain/contracts/i_transaction_repository.dart`
- Create: `lib/domain/contracts/i_merchant_rule_repository.dart`
- Create: `lib/domain/contracts/i_reward_goal_repository.dart`
- Create: `lib/domain/contracts/i_backup_service.dart`
- Test: `test/domain/entities/domain_entities_test.dart`

**Interfaces:**
- Consumes: `BudgetCalculator`, `EnvelopeHealth`, `EnvelopeBalanceSnapshot` (`lib/domain/services/budget_calculator.dart`), `AppException` (`lib/core/errors/app_exception.dart`).
- Produces:
  - `final class DomainValidationException extends AppException`
  - `enum EnvelopeType { expense('expense'), savings('savings'), selfReward('self_reward'), fixedBill('fixed_bill') }` + `static EnvelopeType fromStorage(String raw)`
  - `enum TransactionType { expense('expense'), income('income'), envelopeTransfer('envelope_transfer') }` + `static TransactionType fromStorage(String raw)`
  - `enum InputSource { scanReceipt('scan_receipt'), qrisScreenshot('qris_screenshot'), quickText('quick_text'), manual('manual') }` + `static InputSource fromStorage(String raw)`
  - `enum CategoryMatchTier { userMemory, localDictionary, envelopeName, fallback }`
  - `class EnvelopeEntity` & `class EnvelopeSummary { final EnvelopeEntity envelope; final int totalSpent; int get remaining; double get remainingRatio; EnvelopeHealth get health; EnvelopeBalanceSnapshot toBalanceSnapshot(); }`
  - `class AppSettingsEntity` (with `copyWith`), `class BudgetPeriodEntity` (with `copyWith`), `class TransactionEntity`, `class TransactionSplitEntity`, `class TransactionWithSplits`, `class MerchantRuleEntity`, `class RewardGoalEntity` (with `copyWith`).
  - `class DraftSplitItem`, `class TransactionDraft`, `class ConfirmedSplitInput`, `class ConfirmedTransactionInput`, `class ExtractedLineItem`, `class RawReceiptExtraction`, `class RestoreSummary`.
  - Repository & engine interfaces:
    - `IInputAdapter<TPayload>`: `InputSource get source; Future<TransactionDraft> parse(TPayload payload, List<EnvelopeSummary> userEnvelopes);`
    - `IReceiptExtractor`: `Future<RawReceiptExtraction> extractFromImage({required String imagePath, required bool isScreenshotQris});`
    - `IImagePreprocessor`: `Future<String> preprocessForOcr(String sourcePath); Future<void> cleanupTempFile(String processedPath);`
    - `ISettingsRepository`: `Future<AppSettingsEntity> getSettings(); Stream<AppSettingsEntity> watchSettings(); Future<void> saveSettings(AppSettingsEntity settings);`
    - `IPeriodRepository`: `Future<BudgetPeriodEntity?> getActivePeriod(); Stream<BudgetPeriodEntity?> watchActivePeriod(); Future<BudgetPeriodEntity?> getById(String id); Future<void> createPeriodWithEnvelopesAtomic({required BudgetPeriodEntity period, required List<EnvelopeEntity> envelopes, required AppSettingsEntity updatedSettings}); Future<void> closePeriodWithRolloverAtomic({required String periodId, required DateTime closedAtUtc, RewardGoalEntity? updatedRewardGoal, EnvelopeEntity? updatedTargetEnvelope});`
    - `IEnvelopeRepository`: `Future<List<EnvelopeEntity>> getByPeriod(String periodId); Future<List<EnvelopeSummary>> getSummariesByPeriod(String periodId); Stream<List<EnvelopeSummary>> watchSummariesByPeriod(String periodId); Future<EnvelopeEntity?> getById(String id); Future<void> saveEnvelope(EnvelopeEntity envelope); Future<void> softDeleteEnvelope(String envelopeId, DateTime deletedAtUtc); Future<void> transferRolloverAtomic({required String fromEnvelopeId, required String toEnvelopeId, required int amount, required TransactionEntity auditTransaction, required TransactionSplitEntity auditSplit});`
    - `ITransactionRepository`: `Future<void> saveTransactionAtomic(TransactionEntity tx, List<TransactionSplitEntity> splits); Future<void> softDeleteTransaction(String transactionId, DateTime deletedAtUtc); Future<void> restoreTransaction(String transactionId, DateTime updatedAtUtc); Future<TransactionWithSplits?> getById(String transactionId); Stream<List<TransactionWithSplits>> watchByPeriod(String periodId); Stream<List<TransactionWithSplits>> watchByEnvelope(String envelopeId);`
    - `IMerchantRuleRepository`: `Future<MerchantRuleEntity?> findByNormalizedMerchant(String normalizedMerchant); Future<List<MerchantRuleEntity>> getAllRules(); Stream<List<MerchantRuleEntity>> watchAllRules(); Future<void> learnRule({required String normalizedMerchant, required String preferredEnvelopeName, required DateTime nowUtc}); Future<void> deleteRule(String id);`
    - `IRewardGoalRepository`: `Future<List<RewardGoalEntity>> getActiveGoals(); Stream<List<RewardGoalEntity>> watchActiveGoals(); Future<RewardGoalEntity?> getById(String id); Future<void> saveGoal(RewardGoalEntity goal); Future<void> softDeleteGoal(String id, DateTime deletedAtUtc);`
    - `IBackupService`: `Future<String> exportBackupFile(); Future<RestoreSummary> importBackupFile(String filePath); Future<String> exportPeriodToCsv(String periodId);`

- [ ] **Step 1: Write the failing test in `test/domain/entities/domain_entities_test.dart`**

Assert:
1. `EnvelopeType.fromStorage`, `TransactionType.fromStorage`, and `InputSource.fromStorage` round-trip all SQLite `CHECK` strings (`'self_reward'`, `'fixed_bill'`, `'envelope_transfer'`, `'qris_screenshot'`, `'scan_receipt'`, `'quick_text'`, `'manual'`) and fall back safely on unknown strings.
2. `EnvelopeSummary(envelope: ..., totalSpent: 320000)` with `allocatedAmount: 400000, rolloverInAmount: 0` delegates to `BudgetCalculator` (`remaining == 80000`, `remainingRatio == 0.20`, `health == EnvelopeHealth.warning`, and `toBalanceSnapshot().remaining == 80000`).
3. `DomainValidationException('Alokasi tidak valid')` is an `AppException`.

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/domain/entities/domain_entities_test.dart`
Expected: FAIL (`uri_does_not_exist` on entity/contract imports).

- [ ] **Step 3: Implement `DomainValidationException`, all domain entities, and all `lib/domain/contracts/*.dart` interfaces**

Keep all classes immutable (`const` constructors, `final` fields) with zero external framework imports in `lib/domain/`.

- [ ] **Step 4: Run `flutter analyze` and test**

Run: `flutter analyze && flutter test test/domain/entities/domain_entities_test.dart`
Expected: PASS (`No issues found!`).

- [ ] **Step 5: Commit**

```powershell
git add lib/core/errors/app_exception.dart lib/domain/entities lib/domain/contracts test/domain/entities/domain_entities_test.dart
git commit -m "feat(domain): add pure offline entities, DTOs, and repository contracts"
```

---

### Task 2: `MerchantNormalizer` & `LocalQuickTextParser`

**Files:**
- Create: `lib/core/utils/merchant_normalizer.dart`
- Create: `lib/domain/services/local_quick_text_parser.dart`
- Test: `test/core/utils/merchant_normalizer_test.dart`
- Test: `test/domain/services/local_quick_text_parser_test.dart`

**Interfaces:**
- Produces:
  - `abstract final class MerchantNormalizer`:
    - `static String normalize(String raw)` — lowercases, preserves internal brand dots between letters (`by.u`), replaces other punctuation/separators (`-`, `/`, `_`, `,`, `*`) with spaces, strips corporate prefixes (`pt`, `cv`, `ud`, `tbk`, `qris`), strips trailing branch/store codes matching `^[a-z]?\d{3,}$` (when preceded by at least one word, e.g. `'Indomaret T245'` -> `'indomaret'`, `'Kopi Kenangan #0042'` -> `'kopi kenangan'`), and collapses whitespace.
  - `class QuickTextParseResult { final String description; final int amount; const QuickTextParseResult({required this.description, required this.amount}); }`
  - `abstract final class LocalQuickTextParser`:
    - `static QuickTextParseResult? tryParse(String rawInput)` — extracts integer Rupiah amount and cleaned merchant/note in `<20ms` with **zero `double` arithmetic**:
      - Multiplier suffixes (`rb`, `ribu`, `k` -> `1000`; `jt`, `juta` -> `1000000`) support integer and fractional notation (`"22.5rb"` / `"22,5k"` -> `22500`, `"1.25jt"` -> `1250000`).
      - Plain Rupiah tokens without suffix (`"35000"`, `"Rp 35.000"`, `"Rp1.500.000"`) strip `Rp`/`IDR` and thousand-grouping dots/commas -> `35000`, `1500000`.
      - Strips boundary Indonesian filler words (`beli`, `buat`, `bayar`, `pakai`, `pake`, `di`, `tadi`, `untuk`) from `description`; if no descriptive text remains (e.g. `"25rb"`), defaults `description` to `'Pengeluaran Cepat'`.
      - Returns `null` when input is empty, has no positive amount, or exceeds `999_999_999_999`.

- [ ] **Step 1: Write failing unit tests in `merchant_normalizer_test.dart` and `local_quick_text_parser_test.dart`**

Cover all Review Focus #2 cases:
- `MerchantNormalizer.normalize('PT. Indomaret Prisma - T245') == 'indomaret prisma'`
- `MerchantNormalizer.normalize('  KOPI KENANGAN #0042  ') == 'kopi kenangan'`
- `MerchantNormalizer.normalize('by.U Digital') == 'by.u digital'` and `'Roti O Stasiun'` -> `'roti o stasiun'`
- `LocalQuickTextParser.tryParse`:
  - `'pertalite 30rb'` -> `('pertalite', 30000)`
  - `'beli kopi kenangan 28k'` -> `('kopi kenangan', 28000)`
  - `'makan siang 22.5rb'` & `'makan siang 22,5ribu'` -> `('makan siang', 22500)`
  - `'gaji 1.2jt'` -> `('gaji', 1200000)` and `'tabungan 1,25juta'` -> `('tabungan', 1250000)`
  - `'Rp 35.000 parkir'` & `'35000 parkir'` -> `('parkir', 35000)`
  - `'by.u 50rb'` -> `('by.u', 50000)`
  - `'25rb'` -> `('Pengeluaran Cepat', 25000)`
  - `''`, `'kopi saja'`, `'0rb'`, `'-10rb'` -> `null`

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/core/utils/merchant_normalizer_test.dart test/domain/services/local_quick_text_parser_test.dart`
Expected: FAIL (missing files).

- [ ] **Step 3: Implement `MerchantNormalizer` and `LocalQuickTextParser`**

Compute fractional suffix amounts purely with integer power-of-10 scaling (`whole * multiplier + fracInt * (multiplier ~/ pow10)`), never `double.parse`.

- [ ] **Step 4: Run `flutter analyze` and tests**

Run: `flutter analyze && flutter test test/core/utils/merchant_normalizer_test.dart test/domain/services/local_quick_text_parser_test.dart`
Expected: PASS (`No issues found!`).

- [ ] **Step 5: Commit**

```powershell
git add lib/core/utils/merchant_normalizer.dart lib/domain/services/local_quick_text_parser.dart test/core/utils/merchant_normalizer_test.dart test/domain/services/local_quick_text_parser_test.dart
git commit -m "feat(domain): add MerchantNormalizer and integer LocalQuickTextParser"
```

---

### Task 3: 3-Tier `CategoryResolver` & `StreakEngine`

**Files:**
- Create: `lib/domain/services/category_resolver.dart`
- Create: `lib/domain/services/streak_engine.dart`
- Test: `test/domain/services/category_resolver_test.dart`
- Test: `test/domain/services/streak_engine_test.dart`

**Interfaces:**
- Consumes: `MerchantNormalizer`, `EnvelopeSummary`, `EnvelopeType`, `CategoryMatchTier`, `IMerchantRuleRepository`, `AppSettingsEntity`, `PaydayDateUtils`.
- Produces:
  - `class CategoryTagEntry { final String tag; final List<String> envelopeAliases; final List<String> keywords; }`
  - `class MerchantDictionary { final int version; final List<CategoryTagEntry> entries; factory MerchantDictionary.fromJsonString(String rawJson); }`
  - `class CategoryResolution { final String envelopeId; final double confidence; final CategoryMatchTier tier; const CategoryResolution({required this.envelopeId, required this.confidence, required this.tier}); }`
  - `class CategoryResolver`:
    - `const CategoryResolver({required IMerchantRuleRepository ruleRepository, required MerchantDictionary dictionary})`
    - `Future<CategoryResolution?> resolve({required String rawText, required List<EnvelopeSummary> activeEnvelopes})`:
      - Returns `null` only if `activeEnvelopes` is empty.
      - **Tier 1 (`0.98`, `userMemory`):** Exact match on `normalized` via `ruleRepository.findByNormalizedMerchant(normalized)`, or longest stored rule whose `normalizedMerchant` appears as a whole-token substring in `normalized` via `getAllRules()`. Matches `rule.preferredEnvelopeName` case-insensitively against `activeEnvelopes`; if that envelope no longer exists in `activeEnvelopes`, falls through to Tier 2.
      - **Tier 2 (`0.85`, `localDictionary`):** Scans `dictionary.entries` (longest keyword match first) against `normalized`; maps the matched tag to an active envelope whose normalized `name` matches any `envelopeAliases` (or by `EnvelopeType`: `self_reward -> EnvelopeType.selfReward`, `savings -> EnvelopeType.savings`, `bills_utilities -> EnvelopeType.fixedBill`).
      - **Tier 3 (`0.80` `envelopeName` / `0.50` `fallback`):** Checks if any active envelope's normalized name (length `>= 3`) matches `normalized`; else falls back (`0.50`) to the first envelope with `includeInSafeToSpend == true` (or `activeEnvelopes.first`).
  - `abstract final class StreakEngine`:
    - `static String isoWeekKey(DateTime localDate)` -> `'YYYY-Www'` (ISO-8601 week number, Monday-start).
    - `static AppSettingsEntity registerActivity({required AppSettingsEntity current, required DateTime activityLocalTime, DateTime? updatedAtUtc})`:
      - Replenishes `streakFreezesLeft` to `1` when `current.lastFreezeResetWeek != isoWeekKey(activityLocalTime)`.
      - Computes calendar day gap using UTC date difference between `PaydayDateUtils.parseIsoDate(lastLoggedDate)` and `activityLocalTime` date:
        - `lastLoggedDate == null`: `currentStreak = 1`, `longestStreak = max(longest, 1)`, `lastLoggedDate = todayIso`.
        - `dayGap <= 0` (same day OR backdated receipt earlier than `lastLoggedDate`): preserves `currentStreak`, `longestStreak`, and `lastLoggedDate` unchanged.
        - `dayGap == 1`: `currentStreak + 1`, updates `longestStreak` and `lastLoggedDate`.
        - `dayGap == 2 && freezesLeft > 0`: consumes 1 freeze (`freezesLeft - 1`), `currentStreak + 1`, updates `longestStreak` and `lastLoggedDate`.
        - `dayGap >= 3 || (dayGap == 2 && freezesLeft == 0)`: resets `currentStreak = 1`, preserves `longestStreak`, updates `lastLoggedDate`.

- [ ] **Step 1: Write failing unit tests in `category_resolver_test.dart` and `streak_engine_test.dart`**

Using the real `File('assets/data/id_merchant_dict.json').readAsStringSync()` in `category_resolver_test.dart` plus an in-memory fake `IMerchantRuleRepository`, test:
1. User memory overrides default dictionary (`"Alfamart"` defaults to `"Makan"` `0.85` in dictionary, but once user learns `"alfamart" -> "Jajan"`, resolves to `"Jajan"` with `0.98` `CategoryMatchTier.userMemory`).
2. Stale rule fallthrough (Review Focus #3): learned rule `"kopi kenangan" -> "Ngopi Kantor"` when `"Ngopi Kantor"` is absent in Period 2 falls through to dictionary Tier 2 (`"Jajan"`, `0.85`).
3. Custom envelope name Tier 3 (`"Royal Canin Kucing"` matches user's custom `"Kucing"` envelope at `0.80`; unknown `" Belanja Misterius "` falls back at `0.50` to first flexible envelope).
4. `StreakEngine` (Review Focus #4): first log -> `1`; second log on same day -> stays `1`; next day -> `2`; backdated receipt 4 days earlier -> stays `2` with `lastLoggedDate` unchanged; 1-day gap (`Nov 26 -> Nov 28`) with `1` freeze -> `currentStreak == 3` and `streakFreezesLeft == 0`; another 1-day gap in same ISO week (`freezesLeft == 0`) -> resets to `1` while keeping `longestStreak == 3`; new ISO week replenishes `streakFreezesLeft` to `1`.

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/domain/services/category_resolver_test.dart test/domain/services/streak_engine_test.dart`
Expected: FAIL (missing files).

- [ ] **Step 3: Implement `CategoryResolver` and `StreakEngine`**

Ensure keyword matching uses word/phrase boundary awareness so short keywords like `'xl'` or `'tj'` never false-match insideunrelated words like `'extra'`.

- [ ] **Step 4: Run `flutter analyze` and tests**

Run: `flutter analyze && flutter test test/domain/services/category_resolver_test.dart test/domain/services/streak_engine_test.dart`
Expected: PASS (`No issues found!`).

- [ ] **Step 5: Commit**

```powershell
git add lib/domain/services/category_resolver.dart lib/domain/services/streak_engine.dart test/domain/services/category_resolver_test.dart test/domain/services/streak_engine_test.dart
git commit -m "feat(domain): implement 3-tier CategoryResolver and StreakEngine with weekly freeze"
```

---

### Task 4: Drift SQLite Schema, Indexes, Foreign Keys & Codegen

**Files:**
- Create: `lib/data/local/tables/sakuseru_tables.dart`
- Create: `lib/data/local/app_database.dart`
- Create (Generated): `lib/data/local/app_database.g.dart`
- Modify: `analysis_options.yaml` (exclude `**/*.g.dart` if needed so generated Drift files keep `flutter analyze` at 0 issues)
- Test: `test/data/local/app_database_test.dart`

**Interfaces:**
- Produces:
  - 7 Drift tables in `sakuseru_tables.dart` with exact SQLite table & column names matching `docs/database.md` §2 (`app_settings`, `budget_periods`, `envelopes`, `transactions`, `transaction_splits`, `merchant_category_rules`, `reward_goals`).
  - `@DriftDatabase(...) class AppDatabase extends _$AppDatabase`:
    - `AppDatabase(QueryExecutor executor)`
    - `factory AppDatabase.inMemory()` (`NativeDatabase.memory()`)
    - `static Future<AppDatabase> openDefault()` (opens `sakuseru.sqlite` in `getApplicationDocumentsDirectory()` via `NativeDatabase.createInBackground`)
    - `schemaVersion => 1`
    - `MigrationStrategy`:
      - `onCreate`: creates all tables, executes the 4 partial indexes verbatim (`idx_envelopes_period`, `idx_transactions_period_date`, `idx_splits_tx`, `idx_splits_envelope` from `docs/database.md` §3), and seeds `app_settings` (`id = 1`, `display_name = 'Sobat Saku'`, `default_payday_day = 25`, `streak_freezes_left = 1`).
      - `beforeOpen`: executes `PRAGMA foreign_keys = ON;` and ensures `app_settings(id = 1)` exists.

- [ ] **Step 1: Write failing schema, index & foreign-key tests in `test/data/local/app_database_test.dart`**

In `test/data/local/app_database_test.dart`, assert against `AppDatabase.inMemory()`:
1. `app_settings` singleton row `id = 1` is seeded automatically on open (`displayName == 'Sobat Saku'`, `defaultPaydayDay == 25`, `streakFreezesLeft == 1`).
2. `sqlite_master` contains all 7 table names and all 4 partial index names (`idx_envelopes_period`, `idx_transactions_period_date`, `idx_splits_tx`, `idx_splits_envelope`).
3. `PRAGMA foreign_keys` is `1` (inserting a `transaction_splits` row referencing a non-existent `envelope_id` throws a SQLite foreign key error).

- [ ] **Step 2: Run test before implementation to verify RED failure**

Run: `flutter test test/data/local/app_database_test.dart`
Expected: FAIL (`app_database.dart` does not exist).

- [ ] **Step 3: Implement `sakuseru_tables.dart` and `app_database.dart`, then generate `app_database.g.dart`**

Run: `dart run build_runner build --delete-conflicting-outputs`
Expected: `lib/data/local/app_database.g.dart` generated with 0 errors.

- [ ] **Step 4: Run `flutter analyze` and `app_database_test.dart`**

Run: `flutter analyze && flutter test test/data/local/app_database_test.dart`
Expected: PASS (`No issues found!` — confirms `drift` + `sqlite3` native assets work cleanly on Dart `3.14.0` / Flutter `3.50.1`).

- [ ] **Step 5: Commit**

```powershell
git add analysis_options.yaml lib/data/local test/data/local/app_database_test.dart
git commit -m "feat(data): setup Drift SQLite v1 schema, partial indexes, and foreign keys"
```

---

### Task 5: Drift Concrete Repositories (Reactive Streams, Soft-Delete Undo & Zero Double-Deduction)

**Files:**
- Create: `lib/data/repositories/drift_settings_repository.dart`
- Create: `lib/data/repositories/drift_period_repository.dart`
- Create: `lib/data/repositories/drift_envelope_repository.dart`
- Create: `lib/data/repositories/drift_transaction_repository.dart`
- Create: `lib/data/repositories/drift_merchant_rule_repository.dart`
- Create: `lib/data/repositories/drift_reward_goal_repository.dart`
- Test: `test/data/repositories/drift_repositories_test.dart`

**Interfaces:**
- Consumes: `AppDatabase` (Task 4), all entities & `I*Repository` interfaces (Task 1).
- Produces:
  - `DriftSettingsRepository implements ISettingsRepository`
  - `DriftPeriodRepository implements IPeriodRepository` (`getActivePeriod` / `watchActivePeriod` selects latest period where `is_closed = 0 AND deleted_at IS NULL`; `closePeriodWithRolloverAtomic` marks the period closed and updates any target `RewardGoalEntity` or `EnvelopeEntity` inside a single `db.transaction(...)`)
  - `DriftEnvelopeRepository implements IEnvelopeRepository`:
    - `getSummariesByPeriod` & `watchSummariesByPeriod`: queries active envelopes (`deleted_at IS NULL` ordered by `sort_order ASC`) and aggregates `totalSpent` as `COALESCE(SUM(s.amount), 0)` joining `transaction_splits s` + `transactions t` **only where `s.deleted_at IS NULL AND t.deleted_at IS NULL AND t.tx_type = 'expense'`** (enforcing Review Focus #1!).
    - `transferRolloverAtomic`: inside `db.transaction(...)`, subtracts `amount` from source envelope's `rollover_in_amount`, adds `amount` to destination envelope's `rollover_in_amount`, and inserts `auditTransaction` (`tx_type = 'envelope_transfer'`) + `auditSplit`.
  - `DriftTransactionRepository implements ITransactionRepository`:
    - `saveTransactionAtomic`: inserts `transactions` + all `transaction_splits` inside `db.transaction(...)`.
    - `softDeleteTransaction` & `restoreTransaction`: updates `deleted_at` on both `transactions` and its `transaction_splits` inside `db.transaction(...)` (enforcing Review Focus #5!).
  - `DriftMerchantRuleRepository implements IMerchantRuleRepository`:
    - `learnRule`: if `normalizedMerchant` already exists, increments `match_count = match_count + 1` and updates `preferred_envelope_name` & `updated_at`; otherwise inserts with `match_count = 1`.
  - `DriftRewardGoalRepository implements IRewardGoalRepository`.

- [ ] **Step 1: Write failing integration tests in `test/data/repositories/drift_repositories_test.dart`**

Using `AppDatabase.inMemory()`, assert:
1. Creating a period + 2 envelopes (`Makan`, `Jajan`) atomically emits initial `EnvelopeSummary` stream items with `totalSpent == 0`.
2. Saving a multi-split `expense` transaction (`50.000` `Makan` + `25.000` `Jajan`) updates `watchSummariesByPeriod` reactively; `softDeleteTransaction` drops both `totalSpent` back to `0`; `restoreTransaction` restores `50.000` and `25.000` (Review Focus #5).
3. Executing `transferRolloverAtomic` (`15.000` from `Makan` to `Jajan`) updates `rolloverInAmount` (`-15000` / `+15000`) while keeping `totalSpent` completely unchanged (`tx_type = 'envelope_transfer'` is excluded from `totalSpent` — Review Focus #1).
4. `DriftMerchantRuleRepository.learnRule` inserts `matchCount == 1` on first call and increments to `matchCount == 2` on second call for the same `normalizedMerchant`.

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/data/repositories/drift_repositories_test.dart`
Expected: FAIL (missing repository classes).

- [ ] **Step 3: Implement all 6 `Drift*Repository` classes**

Map UTC `DateTime` <-> epoch milliseconds (`millisecondsSinceEpoch` / `DateTime.fromMillisecondsSinceEpoch(..., isUtc: true)`) consistently across all tables.

- [ ] **Step 4: Run `flutter analyze` and repository tests**

Run: `flutter analyze && flutter test test/data/repositories/drift_repositories_test.dart`
Expected: PASS (`No issues found!`).

- [ ] **Step 5: Commit**

```powershell
git add lib/data/repositories test/data/repositories/drift_repositories_test.dart
git commit -m "feat(data): implement Drift repositories with reactive summaries and atomic undo"
```

---

### Task 6: Unified Non-OCR Input Adapters (`QuickTextAdapter` & `ManualFormAdapter`)

**Files:**
- Create: `lib/data/adapters/quick_text_adapter.dart`
- Create: `lib/data/adapters/manual_form_adapter.dart`
- Test: `test/data/adapters/input_adapters_test.dart`

**Interfaces:**
- Consumes: `IInputAdapter`, `InputSource`, `TransactionDraft`, `DraftSplitItem`, `EnvelopeSummary`, `DomainValidationException`, `LocalQuickTextParser`, `CategoryResolver`.
- Produces:
  - `class QuickTextAdapter implements IInputAdapter<String>` (`source = InputSource.quickText`):
    - Parses raw string via `LocalQuickTextParser.tryParse` (throws `DomainValidationException` if `null` or `userEnvelopes.isEmpty`), resolves `envelopeId` + `confidence` + `matchTier` via `CategoryResolver`, and returns a single-item `TransactionDraft`.
  - `class ManualEntryPayload`:
    - `const ManualEntryPayload({required this.amount, this.merchantName = '', this.selectedEnvelopeId, this.occurredAt, this.paymentMethod, this.note, this.splits})`
  - `class ManualFormAdapter implements IInputAdapter<ManualEntryPayload>` (`source = InputSource.manual`):
    - Validates `amount > 0` and non-empty `userEnvelopes`; if explicit `splits` are provided, validates their sum equals `amount`; else uses `selectedEnvelopeId` (confidence `1.0`) or resolves `merchantName` via `CategoryResolver`, returning a `TransactionDraft`.

- [ ] **Step 1: Write failing tests in `test/data/adapters/input_adapters_test.dart`**

Assert:
1. `QuickTextAdapter.parse('kopi kenangan 28rb', envelopes)` produces `TransactionDraft` with `totalAmount == 28000`, `merchantName == 'kopi kenangan'`, `source == InputSource.quickText`, and maps to the `'Jajan'` envelope.
2. `QuickTextAdapter.parse('tanpa angka', envelopes)` throws `DomainValidationException`.
3. `ManualFormAdapter.parse(ManualEntryPayload(amount: 45000, selectedEnvelopeId: makanId), envelopes)` produces `TransactionDraft` with `confidence == 1.0` and `source == InputSource.manual`.

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/data/adapters/input_adapters_test.dart`
Expected: FAIL (missing adapter files).

- [ ] **Step 3: Implement `QuickTextAdapter` and `ManualFormAdapter`**

Keep both adapters stateless and pure over `CategoryResolver`.

- [ ] **Step 4: Run `flutter analyze` and tests**

Run: `flutter analyze && flutter test test/data/adapters/input_adapters_test.dart`
Expected: PASS (`No issues found!`).

- [ ] **Step 5: Commit**

```powershell
git add lib/data/adapters test/data/adapters/input_adapters_test.dart
git commit -m "feat(adapters): add QuickTextAdapter and ManualFormAdapter producing TransactionDraft"
```

---

### Task 7: Single-Door Application UseCases (`AllocatePayday`, `RecordTransaction`, `TransferEnvelope`, `ClosePeriodRollover`)

**Files:**
- Create: `lib/domain/usecases/allocate_payday_usecase.dart`
- Create: `lib/domain/usecases/record_transaction_usecase.dart`
- Create: `lib/domain/usecases/transfer_envelope_usecase.dart`
- Create: `lib/domain/usecases/close_period_rollover_usecase.dart`
- Test: `test/domain/usecases/sakuseru_usecases_test.dart`

**Interfaces:**
- Consumes: `IPeriodRepository`, `IEnvelopeRepository`, `ITransactionRepository`, `IMerchantRuleRepository`, `ISettingsRepository`, `IRewardGoalRepository`, `MerchantNormalizer`, `PaydayDateUtils`, `StreakEngine`, `BudgetCalculator`, `LedgerIntegrityException`, `DomainValidationException`.
- Produces:
  - `class EnvelopeAllocationDraft { final String name; final EnvelopeType type; final String iconKey; final String colorToken; final int allocatedAmount; final bool includeInSafeToSpend; }`
  - `class AllocatePaydayInput { final String? displayName; final int totalIncome; final int paydayDay; final DateTime referenceDate; final String periodLabel; final List<EnvelopeAllocationDraft> envelopes; }`
  - `class AllocatePaydayUseCase`:
    - `Future<BudgetPeriodEntity> execute(AllocatePaydayInput input)` — validates `totalIncome > 0`, `paydayDay` in `1..31`, `envelopes.isNotEmpty`, `sum(allocatedAmount) <= totalIncome` (and every `allocatedAmount >= 0`), computes `PaydayDateUtils.currentCycleBounds`, and persists period + envelopes + updated `AppSettingsEntity` atomically.
  - `class RecordTransactionUseCase`:
    - `Future<String> execute(ConfirmedTransactionInput input)` — validates `input.totalAmount > 0`, `input.splits.isNotEmpty`, every `split.amount > 0`, and `sum(splits.amount) == input.totalAmount` (else throws `LedgerIntegrityException`); verifies every `split.envelopeId` belongs to `input.periodId`; saves transaction + splits atomically; if `input.didUserConfirmCategory && input.merchantName.trim().isNotEmpty && input.splits.length == 1`, looks up that envelope's `name` and calls `IMerchantRuleRepository.learnRule(normalizedMerchant: MerchantNormalizer.normalize(input.merchantName), preferredEnvelopeName: envelope.name, ...)`; updates `AppSettingsEntity` via `StreakEngine.registerActivity`; returns `transactionId`.
    - `Future<void> undoTransaction(String transactionId, {DateTime? nowUtc})` -> `softDeleteTransaction` (for 4-second `NeoToast` `UNDO`).
    - `Future<void> restoreTransaction(String transactionId, {DateTime? nowUtc})` -> `restoreTransaction`.
  - `class TransferEnvelopeUseCase`:
    - `Future<void> execute({required String periodId, required String fromEnvelopeId, required String toEnvelopeId, required int amount, String? note, DateTime? nowUtc})` — validates `fromEnvelopeId != toEnvelopeId`, `amount > 0`, both envelopes active in `periodId`, and `fromSummary.remaining >= amount` (throws `DomainValidationException` if source envelope lacks surplus); calls `IEnvelopeRepository.transferRolloverAtomic`.
  - `enum RolloverTargetType { rewardGoal, envelope }`
  - `class ClosePeriodRolloverUseCase`:
    - `Future<int> execute({required String periodId, RolloverTargetType? targetType, String? targetId, DateTime? nowUtc})` — sums positive remaining balances `max(0, summary.remaining)` across flexible consumption envelopes (`envelopeType == EnvelopeType.expense && includeInSafeToSpend`), prepares the updated `RewardGoalEntity` (`savedAmount += surplus`, setting `isAchieved = true` & `achievedAt` when `savedAmount >= targetAmount`) or target `EnvelopeEntity` (`rolloverInAmount += surplus`), commits both via `IPeriodRepository.closePeriodWithRolloverAtomic`, and returns the rolled-over Rupiah `surplus`.

- [ ] **Step 1: Write failing end-to-end domain + Drift integration tests in `test/domain/usecases/sakuseru_usecases_test.dart`**

Using real `AppDatabase.inMemory()` + `Drift*Repository` implementations (zero mocks!), test:
1. `AllocatePaydayUseCase` sets up a `Rp 5.000.000` cycle (`paydayDay: 25`) with `Makan`, `Jajan`, `Self-Reward`, and `Tabungan` envelopes.
2. `RecordTransactionUseCase` rejects mismatched split sums (`totalAmount: 50000`, splits `[30000, 15000]`) with `LedgerIntegrityException` and leaves DB untouched.
3. `RecordTransactionUseCase` saves `"Kopi Kenangan"` (`28.000` -> `Jajan`), increments `currentStreak` to `1`, records learned rule `normalizedMerchant == 'kopi kenangan'` with `preferredEnvelopeName == 'Jajan'`, and `undoTransaction(txId)` restores `Jajan` remaining balance back to `100%` while `restoreTransaction(txId)` re-applies it.
4. Overbudget rescue (`TransferEnvelopeUseCase`): after `Jajan` goes `-15.000` overbudget, transferring `15.000` from `Makan` brings `Jajan.remaining` to `0` (`Rp 0`), reduces `Makan.remaining` by `15.000` (not `30.000`!), and rejects a transfer larger than `Makan.remaining` with `DomainValidationException`.
5. `ClosePeriodRolloverUseCase` closes the period and rolls remaining flexible savings into a `RewardGoalEntity` (`targetAmount: 500000`), marking `isAchieved == true` once reached.

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/domain/usecases/sakuseru_usecases_test.dart`
Expected: FAIL (missing usecase files).

- [ ] **Step 3: Implement all 4 UseCases in `lib/domain/usecases/`**

Use `const Uuid().v4()` for generated entity IDs so backup/restore across devices remains collision-free (`docs/database.md` Konvensi Utama).

- [ ] **Step 4: Run `flutter analyze` and usecase tests**

Run: `flutter analyze && flutter test test/domain/usecases/sakuseru_usecases_test.dart`
Expected: PASS (`No issues found!`).

- [ ] **Step 5: Commit**

```powershell
git add lib/domain/usecases test/domain/usecases/sakuseru_usecases_test.dart
git commit -m "feat(domain): implement AllocatePayday, RecordTransaction, TransferEnvelope, and ClosePeriodRollover use cases"
```

---

### Task 8: Riverpod Core Providers & Expanded Architecture Guardrails

**Files:**
- Create: `lib/core/providers/domain_providers.dart`
- Modify: `test/architecture/coding_rules_guard_test.dart`
- Test: `test/core/providers/domain_providers_test.dart`

**Interfaces:**
- Consumes: `AppDatabase`, all 6 `Drift*Repository` classes, `MerchantDictionary`, `CategoryResolver`, `QuickTextAdapter`, `ManualFormAdapter`, all 4 UseCases, `BudgetCalculator`.
- Produces:
  - Overridable `appDatabaseProvider` (`Provider<AppDatabase>`, throwing `UnimplementedError` unless overridden at `ProviderScope` bootstrap or in tests so tests never accidentally open a disk DB) + `merchantDictionaryProvider` (`Provider<MerchantDictionary>`).
  - Repository providers (`settingsRepositoryProvider`, `periodRepositoryProvider`, `envelopeRepositoryProvider`, `transactionRepositoryProvider`, `merchantRuleRepositoryProvider`, `rewardGoalRepositoryProvider`).
  - Engine, adapter & usecase providers (`categoryResolverProvider`, `quickTextAdapterProvider`, `manualFormAdapterProvider`, `allocatePaydayUseCaseProvider`, `recordTransactionUseCaseProvider`, `transferEnvelopeUseCaseProvider`, `closePeriodRolloverUseCaseProvider`).
  - Reactive UI-ready stream providers (`activePeriodStreamProvider`, `activeEnvelopesStreamProvider`, `appSettingsStreamProvider`).

- [ ] **Step 1: Write failing tests in `domain_providers_test.dart` and expand `coding_rules_guard_test.dart`**

In `test/core/providers/domain_providers_test.dart`:
- Create a `ProviderContainer` overriding `appDatabaseProvider` with `AppDatabase.inMemory()` and `merchantDictionaryProvider` with `MerchantDictionary.fromJsonString(File('assets/data/id_merchant_dict.json').readAsStringSync())`.
- Execute `allocatePaydayUseCaseProvider` -> parse `"pertalite 30rb"` via `quickTextAdapterProvider` -> save via `recordTransactionUseCaseProvider` -> verify `activeEnvelopesStreamProvider` emits updated `Bensin` remaining balance reactively.

In `test/architecture/coding_rules_guard_test.dart`, add:
1. `lib/domain/` contains zero imports of `package:drift`, `package:flutter/material.dart`, or `package:material_ui` (pure Dart domain boundary).
2. `lib/features/` (when present) contains zero direct imports of `data/local/` or `Drift*Repository` (`docs/coding-rules.md` §1.1).
3. Expand forbidden Material widget scan across `lib/` to also catch `Card(`, `Chip(`, `ChoiceChip(`, `FilterChip(`, `FloatingActionButton(`, and `Colors.`.

- [ ] **Step 2: Run tests to verify `domain_providers_test.dart` fails**

Run: `flutter test test/core/providers/domain_providers_test.dart test/architecture/coding_rules_guard_test.dart`
Expected: FAIL (`domain_providers.dart` does not exist).

- [ ] **Step 3: Implement `lib/core/providers/domain_providers.dart`**

Register `ref.onDispose(db.close)` on any owned database helper and wire all providers cleanly without code duplication.

- [ ] **Step 4: Run full project verification suite**

Run: `flutter analyze && flutter test`
Expected: `No issues found!` and `100%` of Milestone 1 + Milestone 2 unit, widget, database, usecase, provider, and architecture guard tests PASS.

- [ ] **Step 5: Commit**

```powershell
git add lib/core/providers/domain_providers.dart test/core/providers/domain_providers_test.dart test/architecture/coding_rules_guard_test.dart
git commit -m "feat(di): wire Riverpod domain providers and enforce pure-domain coding guards"
```
