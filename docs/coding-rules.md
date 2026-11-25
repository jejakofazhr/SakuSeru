# Coding Rules & Engineering Guardrails — SakuSeru

**Versi:** 2.0 (100% Full Offline Edition)  
**Tujuan:** Aturan wajib bagi pengembang maupun *AI Coding Assistant* agar repositori SakuSeru tetap mematuhi **100% Custom NeoBut Primitives**, **100% Offline (Zero Server)**, dan bebas dari **double function**.

---

## 1. Aturan Emas Anti-Duplikasi (Strict DRY)

1. **DILARANG membuat jalur penyimpanan transaksi kedua.**
   * Seluruh pencatatan transaksi (Kamera Struk, QRIS Share Sheet, Quick Text, Manual) **WAJIB** bermuara ke `RecordTransactionUseCase.execute()`.
   * Dilarang memanggil DAO Drift langsung dari *Widget* UI atau *Notifier/Controller* layar.
2. **DILARANG menulis rumus keuangan di dalam Widget UI.**
   * Perhitungan sisa pos, persentase *progress bar*, status warna (`safe`/`warning`/`overbudget`), dan *Safe-to-Spend* **WAJIB** memanggil `BudgetCalculator`.
3. **DILARANG menduplikasi utilitas format & normalisasi.**
   * Format Rupiah wajib lewat `IdrFormatter.format(int amount)` atau widget `NeoCurrencyText`.
   * Normalisasi nama merchant wajib lewat `MerchantNormalizer.normalize(String raw)`.
   * Perhitungan tanggal akhir siklus gajian (termasuk tanggal 29/30/31 di bulan Februari) wajib lewat `PaydayDateUtils`.
4. **DILARANG mengulang logika preprocessing gambar.**
   * Kamera dan *Share Sheet* wajib sama-sama melewati `IImagePreprocessor`.

---

## 2. Aturan UI — 100% Custom NeoBut Primitives

1. **DILARANG memasang *styled UI library* eksternal** (`shadcn_flutter`, `flutter_shadcn_ui`, dll.) atau mengandalkan gaya bawaan Material 3 (`ElevatedButton`, `Card`, `FilledButton`, `Chip`) untuk elemen utama.
2. **DILARANG menulis `Border.all` atau `BoxShadow` manual di dalam folder `lib/features/`.** Seluruh permukaan wajib membungkus `NeoSurface` dan seluruh elemen klik wajib membungkus `NeoPressable`.
3. **DILARANG meng-hardcode warna Hex (`Color(0xFF...)`) di luar `lib/core/design_system/tokens/neo_colors.dart`.** Selalu ambil warna dari `context.neoTheme.<token>`.
4. **Seluruh angka nominal uang wajib memakai `NeoCurrencyText`** (mengaktifkan `FontFeature.tabularFigures()`).

---

## 3. Aturan Full Offline, Privasi & Integritas Database

1. **ZERO Backend & Network Dependencies:** Dilarang menambahkan SDK `supabase_flutter`, `firebase_*`, panggilan HTTP API eksternal, atau API Key pihak ketiga ke dalam proyek MVP.
2. **Tipe Data Mata Uang:** Nominal Rupiah **WAJIB** bertipe `int` (Dart) dan `INTEGER` (SQLite). **DILARANG KERAS** memakai `double` untuk menyimpan uang.
3. **Atomic Transactions:** Penulisan `transactions` + `transaction_splits`, pemindahan saldo antar pos (`TransferEnvelopeUseCase`), serta proses *Restore* dari file `.sakuseru` wajib dibungkus dalam `db.transaction(() async { ... })`.
4. **Soft Delete Only:** Dilarang melakukan `DELETE FROM` permanen pada transaksi/pos agar fitur **Undo (4 detik)** dan riwayat tetap utuh. Selalu gunakan `deleted_at`.
5. **Hapus Cache Foto:** File gambar sementara yang diproses oleh `MlKitSpatialReceiptExtractor` wajib dihapus segera setelah `TransactionDraft` selesai dibuat.

---

## 4. Konvensi Penamaan & Struktur Kode

| Jenis Artefak | Konvensi Penamaan | Contoh |
| :--- | :--- | :--- |
| File Dart | `snake_case.dart` | `neo_folder_card.dart`, `spatial_line_parser.dart` |
| Abstract Interface | Prefiks `I` + `PascalCase` | `ITransactionRepository`, `IReceiptExtractor`, `IBackupService` |
| Implementasi Konkret | Deskriptif + nama kontrak | `DriftTransactionRepository`, `MlKitSpatialReceiptExtractor` |
| Use Case | `<Verb><Noun>UseCase` | `RecordTransactionUseCase`, `ClosePeriodRolloverUseCase` |
| Komponen UI NeoBut | Prefiks `Neo` + `PascalCase` | `NeoSurface`, `NeoPressable`, `NeoButton`, `NeoFolderCard` |
| Provider Riverpod | Akhiran `Provider` | `activeEnvelopesProvider`, `safeToSpendProvider` |

---

## 5. Checklist Wajib Sebelum Commit / PR

* [ ] Tidak ada paket jaringan/backend (`supabase`, `http`, `dio`) yang masuk ke `pubspec.yaml`.
* [ ] Tidak ada `Color(0xFF...)`, `Border.all`, atau `BoxShadow` di dalam `lib/features/`.
* [ ] Tidak ada perhitungan saldo atau *Safe-to-Spend* di luar `BudgetCalculator`.
* [ ] Semua penyimpanan transaksi melewati `RecordTransactionUseCase`.
* [ ] Tidak ada tipe `double` untuk nominal Rupiah.
* [ ] `dart analyze` bersih tanpa warning dan seluruh *unit test* (`BudgetCalculator`, `SpatialLineParser`, `LocalQuickTextParser`, `CategoryResolver`) lulus $100\%$.