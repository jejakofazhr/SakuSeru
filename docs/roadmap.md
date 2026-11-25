# Roadmap & Sprint Checklist Pengembangan MVP — SakuSeru

**Versi:** 2.0 (100% Full Offline Edition — Tanpa Supabase/Server)  
**Estimasi Durasi:** 4–6 Minggu (jauh lebih ringkas karena tanpa pengembangan backend, auth cloud, maupun sync worker)  
**Prinsip Eksekusi:** Bangun fondasi Design System NeoBut dan Domain Engine terlebih dahulu sebelum merakit layar fitur agar kode bersih dan bebas *double function*.

---

## Milestone 0: Inisialisasi Proyek Flutter Full Offline (Minggu 1 — Hari 1–2)
*Target: Repositori bersih, linter ketat, font Poppins dan aset kamus lokal terpasang.*

* [ ] Inisialisasi proyek Flutter (`flutter create --org id.sakuseru sakuseru`) dengan Dart 3+.
* [ ] Konfigurasi `analysis_options.yaml` (lint ketat + `riverpod_lint`).
* [ ] Pasang dependensi inti (100% lokal):
  * State & Routing: `flutter_riverpod`, `riverpod_annotation`, `go_router`.
  * Database Lokal: `drift`, `sqlite3_flutter_libs`, `path_provider`, `uuid`.
  * OCR & Media: `google_mlkit_text_recognition`, `image_picker`, `flutter_image_compress`, `receive_sharing_intent`.
  * Backup & Keamanan: `file_picker`, `share_plus`, `local_auth`, `flutter_secure_storage`, `crypto`, `intl`.
* [ ] Tambahkan aset font **Poppins** (400, 500, 600, 700) dan file awal `assets/data/id_merchant_dict.json` di `pubspec.yaml`.
* [ ] Masukkan seluruh dokumen `docs/*.md` v2.0 ke repositori dan hapus `docs/API_Contract.md` (sudah tidak diperlukan).

---

## Milestone 1: Design System NeoBut — 100% Custom Primitives (Minggu 1–2)
*Target: Seluruh komponen UI NeoBut selesai dan terverifikasi di halaman katalog internal.*

* [ ] Buat token fondasi (`neo_colors.dart`, `neo_typography.dart`, `neo_spacing.dart`) dan `NeoTheme` (`ThemeExtension`).
* [ ] Bangun 3 Primitif Inti:
  * [ ] `NeoSurface` (border solid hitam + *hard shadow* tanpa blur).
  * [ ] `NeoPressable` (animasi tekan *tactile* `80ms`, *haptic feedback*, status *disabled*, aksesibilitas).
  * [ ] `NeoInputShell` (border/shadow berubah warna saat *focus* dan *error*).
* [ ] Bangun komponen komposisi keuangan:
  * [ ] `NeoCurrencyText` + `IdrFormatter` (`tabular-nums`).
  * [ ] `NeoButton` (`primary`, `secondary`, `reward`, `danger`) & `NeoScanFab`.
  * [ ] `NeoIconBadge`, `NeoPillChip`, dan `NeoProgressBar`.
  * [ ] `NeoFolderCard` (adaptasi *Tabbed Folder Card* NeoBut untuk kartu pos amplop).
  * [ ] `NeoSafeToSpendCard`, `NeoNumpad`, dan `NeoToast` (dengan tombol `Undo` 4 detik).
* [ ] Bangun layar internal `NeoCatalogScreen` untuk uji *feel* tombol & animasi di HP fisik.

---

## Milestone 2: Domain Layer, Drift SQLite & Unit Tests (Minggu 2–3)
*Target: Seluruh otak finansial dan database lokal berjalan 100% teruji.*

* [ ] Buat entitas murni dan seluruh *abstract interface* di `lib/domain/contracts/`.
* [ ] Implementasikan `BudgetCalculator`, `PaydayDateUtils`, `StreakEngine` (termasuk *Streak Freeze* mingguan), `MerchantNormalizer`, `LocalQuickTextParser`, dan `CategoryResolver` (3-Tier Local Engine).
* [ ] Implementasikan seluruh *UseCase*: `AllocatePaydayUseCase`, `RecordTransactionUseCase`, `TransferEnvelopeUseCase`, `ClosePeriodRolloverUseCase`.
* [ ] Setup skema tabel & DAO **Drift (SQLite)** sesuai `docs/Database_Schema.md` v2.0 (beserta indeks performa).
* [ ] Tulis **Unit Test wajib** (`test/domain/`):
  * [ ] Rumus *Safe-to-Spend* pada hari terakhir periode & kasus saldo minus.
  * [ ] Kasus batas tanggal gajian (misal tanggal 31 pada bulan Februari 28/29 hari).
  * [ ] Integritas ledger `RecordTransactionUseCase` dan pembatalan transaksi (*Undo*).
  * [ ] Akurasi `LocalQuickTextParser` (variasi `25rb`, `25.5k`, `1.2jt`, `30000`).
  * [ ] Prioritas 3 lapis `CategoryResolver` (Memori Pengguna mengalahkan Kamus Bawaan).

---

## Milestone 3: Onboarding Instan, Dashboard & Amplop (Minggu 3–4)
*Target: Pengguna bisa langsung mengatur gaji tanpa login, melihat amplop NeoBut, dan mencatat pengeluaran via Quick Text atau Manual.*

* [ ] Konfigurasi `GoRouter` (4 tab Bottom Nav + `NeoScanFab` di tengah + rute detail & modal).
* [ ] Bangun `PaydayRitualScreen` (Stepper 3 langkah: Input Gaji & Tanggal $\rightarrow$ Pilih Pos $\rightarrow$ Geser Slider Alokasi $100\%$).
* [ ] Bangun `DashboardScreen`:
  * [ ] Hero `NeoSafeToSpendCard` + badge *Daily Streak*.
  * [ ] Kolom `QuickTextBar` (langsung panggil `QuickTextAdapter` $< 20\text{ms}$).
  * [ ] Grid 2 kolom `NeoFolderCard` yang reaktif terhadap Drift Stream.
* [ ] Bangun `EnvelopeDetailScreen` & `TransferEnvelopeSheet` (aksi *"Pinjam dari Pos Lain"* saat pos merah).
* [ ] Bangun `NeoConfirmationSheet` (versi manual + `NeoNumpad` + koreksi kategori 1-tap + `NeoToast` dengan `Undo`).

---

## Milestone 4: 100% Offline Receipt & QRIS Scanner (Minggu 4–5)
*Target: Scan struk fisik dan impor/share screenshot QRIS berjalan < 1,5 detik tanpa internet.*

* [ ] Implementasikan `ImagePreprocessor` (EXIF orientation fix, resize $\le 1280\text{px}$, pembersihan cache otomatis).
* [ ] Implementasikan `SpatialLineParser` (pengelompokan sumbu $Y$, ekstraksi nominal Rupiah, deteksi merchant & grand total Indonesia).
* [ ] Tulis **Unit Test khusus `SpatialLineParser`** menggunakan *mock* koordinat bounding box dari 15+ contoh struk lokal (Indomaret, Alfamart, Pertamina, Warteg, Kopi Kenangan, screenshot QRIS BCA/GoPay/OVO/Dana/ShopeePay).
* [ ] Implementasikan `MlKitSpatialReceiptExtractor` (implementasi dari `IReceiptExtractor`).
* [ ] Hubungkan `CameraReceiptAdapter` (`ReceiptCameraScreen`) dan `QrisShareSheetAdapter` (`receive_sharing_intent`) ke `NeoConfirmationSheet` terpadu.
* [ ] Sempurnakan `assets/data/id_merchant_dict.json` berdasarkan hasil uji coba struk nyata di lapangan.

---

## Milestone 5: Self-Reward, Backup/Restore Mandiri & Polish MVP (Minggu 5–6)
*Target: Aplikasi tahan banting, data aman lewat Backup Mandiri, dan siap uji beta.*

* [ ] Bangun `ActivityRecapScreen` (riwayat transaksi harian, pencarian, dan filter per pos).
* [ ] Bangun `SelfRewardScreen` & `PeriodRolloverScreen` (tutup periode gajian & pindahkan sisa penghematan ke target hadiah dengan animasi konfeti NeoBut).
* [ ] Implementasikan `LocalBackupService` & `BackupRestoreUseCase`:
  * [ ] Ekspor file `.sakuseru` (JSON berversi + checksum SHA-256) via `share_plus`.
  * [ ] Impor & validasi file `.sakuseru` secara atomik via `file_picker`.
  * [ ] Ekspor riwayat periode ke file `.csv`.
* [ ] Bangun `SettingsScreen` (kunci Biometrik/PIN lokal, edit siklus gajian, kelola memori kategori, Backup/Restore & Ekspor CSV).
* [ ] Lakukan **QA Uji Lapangan (7 Hari Pemakaian Nyata dalam Airplane Mode & Harian)** dengan minimal 20 struk kertas dan 10 *screenshot* QRIS.
* [ ] Siapkan build rilis tertutup: **Google Play Internal Testing** & **Apple TestFlight**.

---

## Definition of Done (DoD) Rilis MVP Full Offline

MVP dinyatakan siap rilis apabila:
1. Seluruh alur *Ritual Gajian* $\rightarrow$ *Scan Struk/QRIS* $\rightarrow$ *Simpan* $\rightarrow$ *Saldo Berkurang* $\rightarrow$ *Undo* berjalan mulus $100\%$ dalam **Airplane Mode**.
2. Waktu proses scan struk/QRIS di perangkat $< 1{,}5\text{ detik}$ dengan akurasi nominal & kategori awal $\ge 80\%$ pada sampel struk Indonesia.
3. Proses *Backup* ke file `.sakuseru` dan *Restore* di perangkat bersih mengembalikan $100\%$ data tanpa kehilangan satu rupiah pun.
4. Seluruh *unit test* domain dan `SpatialLineParser` lulus $100\%$, serta tidak ada pelanggaran terhadap `docs/Coding_Rules.md` v2.0.