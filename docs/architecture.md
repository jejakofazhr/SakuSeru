# Arsitektur Sistem & Kontrak Abstraksi — SakuSeru

**Versi:** 2.0 (100% Full Offline + Flutter + 100% Custom NeoBut Primitives + Strict DRY)  
**Target Platform:** Android & iOS (100% On-Device, Zero Backend)  
**Design System:** NeoBut — Tactile Neobrutalism UI (Finance Edition)

---

## 1. Prinsip Arsitektur & Aturan Anti-Duplikasi (Strict DRY)

1. **100% Local-First & Zero-Backend:** Seluruh data hidup di SQLite lokal (**Drift**) tanpa server, tanpa Supabase, dan tanpa antrean sinkronisasi cloud. Respons UI dijamin instan ($< 50\text{ms}$).
2. **Single Entry Point (Anti *Double Function*):** Semua pintu pencatatan transaksi (Kamera Struk, *Share Sheet* QRIS, *Quick Text*, Form Manual) wajib menghasilkan satu DTO seragam (`TransactionDraft`) dan disimpan melalui **satu jalur tunggal**: `RecordTransactionUseCase`.
3. **Pure Domain Calculation:** Seluruh rumus finansial (*Safe-to-Spend*, sisa pos, status warna Hijau/Kuning/Merah, *rollover*, dan *streak*) dilarang keras dihitung di dalam *Widget* UI. Semuanya terpusat di *Pure Dart Domain Service* (`BudgetCalculator` & `StreakEngine`).
4. **Swappable Extractor Abstraction:** Mesin pembaca struk dibungkus di balik *interface* `IReceiptExtractor`. Pada MVP, implementasinya adalah `MlKitSpatialReceiptExtractor` (100% offline). Jika di masa depan ingin menambahkan *On-Device SLM*, cukup membuat implementasi baru tanpa menyentuh lapisan UI atau *UseCase*.
5. **Ledger Integrity:** Nominal Rupiah wajib bertipe `int` penuh tanpa desimal; total `transaction_splits` harus selalu sama dengan `transactions.total_amount`.

---

## 2. Diagram Aliran Abstraksi (Full Offline)

```text
+-----------------------------------------------------------------------+
|                     PRESENTATION LAYER (Flutter)                      |
|   [Dashboard]  [Scan Screen]  [Quick Entry]  [Envelope Detail]        |
|   (Hanya merakit 100% Custom NeoBut Primitives + Riverpod Providers)  |
+---------|---------------------------|---------------------------------+
          |                           |
          | (Multi-Source Input)      | (Read Reactive Streams)
          v                           v
+-----------------------------+   +-------------------------------------+
|     INPUT ADAPTER LAYER     |   |      PURE DOMAIN SERVICES (DRY)     |
| - CameraReceiptAdapter      |   | - BudgetCalculator (Safe-to-Spend,  |
| - QrisShareSheetAdapter     |   |   Envelope Health, Rollover)        |
| - QuickTextAdapter          |   | - StreakEngine (Daily & Freeze)     |
| - ManualFormAdapter         |   | - CategoryResolver (Memory -> Dict) |
+--------------|--------------+   +------------------+------------------+
               | Output Seragam: TransactionDraft    ^
               v                                     |
+----------------------------------------------------+------------------+
|                 APPLICATION USE CASES (SINGLE DOOR)                   |
|  - RecordTransactionUseCase   (Validasi -> Simpan -> Belajar -> Streak)|
|  - TransferEnvelopeUseCase    (Pinjam antar pos / Tambal overbudget)  |
|  - AllocatePaydayUseCase      (Setup periode baru & pembagian gaji)   |
|  - ClosePeriodRolloverUseCase (Tutup bulan & pindah sisa ke Reward)   |
|  - BackupRestoreUseCase       (Ekspor/Impor file .sakuseru & CSV)     |
+--------------|-------------------------------------|------------------+
               |                                     |
               v                                     v
+-----------------------------+   +-------------------------------------+
|   REPOSITORY INTERFACES     |   |      ON-DEVICE ENGINE INTERFACES    |
| - ITransactionRepository    |   | - IReceiptExtractor                 |
| - IEnvelopeRepository       |   |   (Impl: MlKitSpatialReceiptExtractor)|
| - IMerchantRuleRepository   |   | - IImagePreprocessor                |
| - IPeriodRepository         |   | - IBackupService (Local File I/O)   |
+--------------|--------------+   +------------------|------------------+
               v                                     v
+-----------------------------+   +-------------------------------------+
|    LOCAL STORAGE (DRIFT)    |   |   ON-DEVICE ASSETS & ML LIBRARIES   |
| - SQLite (Reactive Streams) |   | - Google ML Kit Text Recognition    |
| - Atomic DB Transactions    |   | - Bundled id_merchant_dict.json     |
+-----------------------------+   +-------------------------------------+
```

---

## 3. Tech Stack Terkunci (Zero Server)

| Lapisan | Teknologi | Peran & Alasan Pemilihan |
| :--- | :--- | :--- |
| **Framework** | **Flutter (Dart 3+)** | *Sealed classes*, *records*, dan performa 60/120fps untuk animasi *tactile* NeoBut. |
| **UI System** | **100% Custom NeoBut Primitives** | `ThemeExtension` + `NeoSurface` + `NeoPressable` + `NeoInputShell`. Tanpa *styled UI library* eksternal. |
| **State Management** | **Riverpod 2.x** (`riverpod_annotation`) | *Dependency injection* bersih untuk kontrak abstraksi dan *unit test* domain. |
| **Local Database** | **Drift (SQLite)** | Query relasional aman tipe (*type-safe*), *atomic transaction*, dan *reactive streams* (`watch*()`). |
| **On-Device OCR** | **`google_mlkit_text_recognition`** | Pembacaan teks + koordinat *bounding box* 100% lokal di perangkat tanpa internet. |
| **Share Sheet** | **`receive_sharing_intent`** | Menerima *screenshot* bukti bayar QRIS/e-wallet langsung ke `QrisShareSheetAdapter`. |
| **Backup & Export** | `file_picker` + `share_plus` + `path_provider` | Ekspor/impor file backup `.sakuseru` (JSON berversi) dan ekspor laporan CSV. |
| **Keamanan Lokal** | `local_auth` + `flutter_secure_storage` | Kunci Biometrik (Sidik Jari/Face ID) atau PIN lokal. |

---

## 4. Kontrak Abstraksi Utama (Dart Interfaces)

Seluruh *interface* ditempatkan di `lib/domain/contracts/`.

### A. Kontrak Unified Input (`IInputAdapter`)
```dart
enum InputSource { scanReceipt, qrisScreenshot, quickText, manual }

class TransactionDraft {
  final String merchantName;
  final int totalAmount;
  final DateTime occurredAt;
  final InputSource source;
  final List<DraftSplitItem> items;
  final double confidence;
  final String? paymentMethod;
  final String? rawNote;

  const TransactionDraft({
    required this.merchantName,
    required this.totalAmount,
    required this.occurredAt,
    required this.source,
    required this.items,
    required this.confidence,
    this.paymentMethod,
    this.rawNote,
  });
}

abstract interface class IInputAdapter<TPayload> {
  InputSource get source;
  Future<TransactionDraft> parse(TPayload payload, List<EnvelopeSummary> userEnvelopes);
}
```

### B. Kontrak Mesin Ekstraksi Struk Lokal (`IReceiptExtractor`)
```dart
abstract interface class IReceiptExtractor {
  /// Mengekstrak struk kertas / screenshot QRIS secara 100% on-device.
  Future<RawReceiptExtraction> extractFromImage({
    required String imagePath,
    required bool isScreenshotQris,
  });
}
```

### C. Kontrak Repository Lokal & Backup (`ITransactionRepository`, `IBackupService`)
```dart
abstract interface class ITransactionRepository {
  Future<void> saveTransactionAtomic(TransactionEntity tx, List<TransactionSplitEntity> splits);
  Future<void> softDeleteTransaction(String transactionId);
  Future<void> restoreTransaction(String transactionId); // Untuk tombol "Undo" di NeoToast
  Stream<List<TransactionWithSplits>> watchByPeriod(String periodId);
}

abstract interface class IBackupService {
  /// Mengekspor seluruh database SQLite ke file JSON berversi (.sakuseru).
  Future<String> exportBackupFile();

  /// Memvalidasi versi skema lalu memulihkan data secara atomik dari file .sakuseru.
  Future<RestoreSummary> importBackupFile(String filePath);

  /// Mengekspor riwayat transaksi satu periode ke format CSV (bisa dibuka di Excel/Sheets).
  Future<String> exportPeriodToCsv(String periodId);
}
```

### D. Single Entry UseCase (`RecordTransactionUseCase`)
```dart
class RecordTransactionUseCase {
  final ITransactionRepository _txRepo;
  final IMerchantRuleRepository _ruleRepo;
  final StreakEngine _streakEngine;

  RecordTransactionUseCase(this._txRepo, this._ruleRepo, this._streakEngine);

  Future<String> execute(ConfirmedTransactionInput input) async {
    // 1. Validasi integritas ledger
    final splitSum = input.splits.fold<int>(0, (sum, item) => sum + item.amount);
    if (splitSum != input.totalAmount || input.totalAmount <= 0) {
      throw const LedgerIntegrityException('Total rincian pos harus sama dengan total transaksi.');
    }

    // 2. Simpan atomik ke Drift SQLite
    final txEntity = input.toEntity();
    await _txRepo.saveTransactionAtomic(txEntity, input.toSplitEntities());

    // 3. Latih memori lokal jika pengguna memilih/mengoreksi kategori untuk 1 pos utama
    if (input.merchantName.trim().isNotEmpty && input.splits.length == 1) {
      await _ruleRepo.learnRule(
        normalizedMerchant: MerchantNormalizer.normalize(input.merchantName),
        envelopeId: input.splits.first.envelopeId,
      );
    }

    // 4. Perbarui Daily Streak terpusat
    await _streakEngine.registerActivity(input.occurredAt);

    return txEntity.id; // Dikembalikan agar NeoToast bisa melakukan "Undo" dalam 4 detik
  }
}
```

### E. Pure Domain Service (`BudgetCalculator`)
Satu sumber kebenaran (*Single Source of Truth*) untuk seluruh perhitungan keuangan.

```dart
enum EnvelopeHealth { safe, warning, overbudget }

class BudgetCalculator {
  const BudgetCalculator._();

  static int remainingAmount({
    required int allocated,
    required int rolloverIn,
    required int totalSpent,
  }) => (allocated + rolloverIn) - totalSpent;

  static double remainingRatio({
    required int allocated,
    required int rolloverIn,
    required int totalSpent,
  }) {
    final limit = allocated + rolloverIn;
    if (limit <= 0) return 0.0;
    return (remainingAmount(allocated: allocated, rolloverIn: rolloverIn, totalSpent: totalSpent) / limit)
        .clamp(0.0, 1.0);
  }

  static EnvelopeHealth evaluateHealth({
    required int allocated,
    required int rolloverIn,
    required int totalSpent,
  }) {
    final rem = remainingAmount(allocated: allocated, rolloverIn: rolloverIn, totalSpent: totalSpent);
    if (rem <= 0) return EnvelopeHealth.overbudget;
    final ratio = remainingRatio(allocated: allocated, rolloverIn: rolloverIn, totalSpent: totalSpent);
    return ratio <= 0.25 ? EnvelopeHealth.warning : EnvelopeHealth.safe;
  }

  static int calculateSafeToSpendToday({
    required List<EnvelopeBalanceSnapshot> flexibleEnvelopes,
    required DateTime today,
    required DateTime periodEndDate,
  }) {
    final totalFlexibleRemaining = flexibleEnvelopes
        .where((e) => e.includeInSafeToSpend)
        .fold<int>(0, (sum, e) => sum + e.remaining);

    if (totalFlexibleRemaining <= 0) return 0;

    final startOfToday = DateTime(today.year, today.month, today.day);
    final endOfPeriod = DateTime(periodEndDate.year, periodEndDate.month, periodEndDate.day);
    final daysLeft = (endOfPeriod.difference(startOfToday).inDays + 1).clamp(1, 366);
    return totalFlexibleRemaining ~/ daysLeft;
  }
}
```

---

## 5. Struktur Folder Proyek (Clean + Feature-First, Full Offline)

```text
assets/
├── fonts/                          # Poppins (400, 500, 600, 700)
└── data/
    └── id_merchant_dict.json       # Kamus lokal merchant & singkatan kasir Indonesia

lib/
├── core/
│   ├── design_system/              # 100% Custom NeoBut Finance Edition
│   │   ├── tokens/                 # neo_colors.dart, neo_typography.dart, neo_spacing.dart
│   │   ├── theme/                  # neo_theme_extension.dart
│   │   ├── primitives/             # neo_surface.dart, neo_pressable.dart, neo_input_shell.dart
│   │   └── components/             # neo_button.dart, neo_folder_card.dart, neo_numpad.dart, dll.
│   ├── utils/                      # idr_formatter.dart, merchant_normalizer.dart, payday_date_utils.dart
│   └── errors/                     # app_exception.dart
├── domain/
│   ├── entities/                   # Pure Dart models (AppSettings, BudgetPeriod, Envelope, Transaction, dll.)
│   ├── contracts/                  # Abstract interfaces (I*Repository, IInputAdapter, IReceiptExtractor, IBackupService)
│   ├── services/                   # BudgetCalculator, StreakEngine, CategoryResolver, LocalQuickTextParser
│   └── usecases/                   # RecordTransactionUseCase, TransferEnvelopeUseCase, ClosePeriodRolloverUseCase, BackupRestoreUseCase
├── data/
│   ├── local/                      # Drift SQLite database, tables, DAOs, local backup I/O
│   ├── ocr/                        # ImagePreprocessor, MlKitSpatialReceiptExtractor, SpatialLineParser, MerchantDictionaryLoader
│   ├── adapters/                   # CameraReceiptAdapter, QrisShareSheetAdapter, QuickTextAdapter, ManualFormAdapter
│   └── repositories/               # DriftTransactionRepository, DriftEnvelopeRepository, DriftMerchantRuleRepository
├── features/
│   ├── onboarding_payday/          # Langsung Ritual Gajian tanpa layar login
│   ├── dashboard/
│   ├── envelopes/
│   ├── transaction_entry/          # Kamera + Satu NeoConfirmationSheet terpadu
│   ├── self_reward/
│   ├── history_recap/
│   └── settings_backup/            # Biometrik/PIN + Backup/Restore .sakuseru + Export CSV
└── main.dart
```

---

## 6. Strategi Keamanan, Privasi & Perlindungan Data Lokal

* **Zero External Data Transmission:** Tidak ada panggilan jaringan untuk transaksi, foto struk, maupun analitik keuangan.
* **Hapus Cache Foto Otomatis:** File temporer hasil foto kamera untuk ML Kit segera dihapus dari direktori *cache* begitu `TransactionDraft` selesai diekstrak.
* **Kunci Aplikasi Lokal:** Mendukung Biometrik (`local_auth`) atau PIN 6-digit tersimpan di *Keychain/Keystore* (`flutter_secure_storage`).
* **Pengingat Backup Berkala:** Karena data 100% di HP, aplikasi menampilkan pengingat ringan (misal setiap akhir periode gajian saat *Rollover*) agar pengguna menyimpan file `.sakuseru` ke tempat aman.