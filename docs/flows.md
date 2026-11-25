# Peta Alur Pengguna, Layar & Matriks UI States — SakuSeru

**Versi:** 2.0 (100% Full Offline Edition — Tanpa Login, Tanpa Cloud Sync)  
**Router:** `GoRouter` (`StatefulShellRoute` untuk 4 Tab Navigasi + Modal Sheets)  
**Design System:** NeoBut — Tactile Neobrutalism UI (100% Custom Primitives)

---

## 1. Peta Rute & Inventaris Layar MVP

Karena aplikasi berjalan **100% lokal di perangkat**, tidak ada layar login, registrasi, maupun verifikasi email. Saat pertama kali dibuka, pengguna langsung diarahkan ke *Ritual Gajian*.

| Rute (`GoRouter`) | Nama Layar | Tipe | Fungsi Utama |
| :--- | :--- | :--- | :--- |
| `/lock` | `AppLockScreen` | Guard Fullscreen | Muncul otomatis saat buka aplikasi hanya jika kunci Biometrik/PIN diaktifkan di Pengaturan. |
| `/payday-setup` | `PaydayRitualScreen` | Stepper (3 Langkah) | Layar pertama untuk pengguna baru: Input gaji & tanggal gajian -> Pilih pos -> Geser slider alokasi hingga $100\%$. |
| `/home` | `DashboardScreen` | Tab 1 (Shell) | *Safe-to-Spend* hari ini, *Quick Text Bar* lokal, *Daily Streak*, dan grid `NeoFolderCard` pos aktif. |
| `/history` | `ActivityRecapScreen` | Tab 2 (Shell) | Riwayat transaksi harian, pencarian lokal, filter per pos/sumber input, dan ringkasan pengeluaran periode berjalan. |
| `/rewards` | `SelfRewardScreen` | Tab 3 (Shell) | Celengan target *Self-Reward*, progres tabungan, dan riwayat *Rollover* penghematan. |
| `/settings` | `SettingsScreen` | Tab 4 (Shell) | Atur siklus gajian, kelola memori kategori lokal, kunci Biometrik/PIN, serta **Backup/Restore & Ekspor CSV**. |
| `/envelopes/:id` | `EnvelopeDetailScreen` | Push Route | Detail satu pos, sisa saldo, riwayat khusus pos tersebut, edit alokasi, dan aksi **"Pinjam dari Pos Lain"**. |
| `/scan` | `ReceiptCameraScreen` | Fullscreen Modal | Kamera scan struk offline (ML Kit OCR) dengan bingkai NeoBut + tombol pilih *screenshot* QRIS dari galeri. |
| `/close-period` | `PeriodRolloverScreen` | Fullscreen Modal | Muncul saat siklus gajian baru tiba untuk memindahkan sisa pos ke *Self-Reward*/Tabungan + pengingat backup. |
| *(Bottom Sheet)* | `NeoConfirmationSheet` | Modal Global | **Layar Konfirmasi Terpadu** untuk seluruh sumber input (Kamera OCR, QRIS Share Sheet, Quick Text, Manual). |
| *(Bottom Sheet)* | `TransferEnvelopeSheet` | Modal | Memindahkan saldo antar pos (menambal pos merah atau memindahkan sisa pos). |
| *(Bottom Sheet)* | `BackupRestoreSheet` | Modal | Ekspor/impor file `.sakuseru` (JSON + checksum SHA-256) dan ekspor laporan periode ke `.csv`. |

**Konfigurasi Bottom Navigation:**  
4 tab utama (`Home`, `Riwayat`, `Reward`, `Atur`) dengan **1 tombol aksi utama mengambang di tengah (`NeoScanFab`)**:
* **Tap:** Buka `ReceiptCameraScreen` (Scan Struk / Pilih Galeri QRIS).
* **Long-Press:** Langsung buka `NeoConfirmationSheet` dalam mode *Manual / `NeoNumpad`*.

---

## 2. Alur Pengguna Inti (*Core User Flows*)

### Flow A: First Launch & Ritual Gajian Instan ($< 60\text{ detik}$, Tanpa Login)
```text
[App Launch]
   │
   ├── (Ada kunci Biometrik/PIN aktif) --> [AppLockScreen]
   │
   ├── (Belum ada periode aktif di SQLite)
   v
[PaydayRitualScreen]
   │ Step 1: Nama panggilan (opsional), Nominal Gaji & Tanggal Gajian (1-31)
   │ Step 2: Pilih Pos Amplop (Preset 1-Tap atau Tambah Kustom: Nama + Ikon + Warna)
   │ Step 3: Geser slider / pilih template 50-30-20 hingga "Sisa Belum Dibagi = Rp 0"
   │         Tap CTA: "KUNCI ANGGARAN BULAN INI!" -> [AllocatePaydayUseCase]
   │         (Konfeti geometris NeoBut + Haptic medium)
   v
[DashboardScreen] (Langsung tampil angka Safe-to-Spend hari ini)
```

### Flow B: Pencatatan Multi-Pintu 100% Offline (*Zero-Duplication Flow*)
Seluruh sumber input bermuara ke satu `TransactionDraft` dan satu `NeoConfirmationSheet`.

```text
[Tap FAB Kamera] --> Foto Struk ---------> ImagePreprocessor --+
[Share QRIS dari HP] --------------------> ImagePreprocessor --+--> MlKitSpatialReceiptExtractor
                                                               |    (Google ML Kit + SpatialLineParser)
[Ketik "pertalite 30rb"] --> LocalQuickTextParser (<20ms) -----+
[Long-Press FAB] ----------> ManualFormAdapter ----------------+
                                                               v
                                                CategoryResolver (3-Tier Lokal)
                                                1. Memori SQLite (merchant_category_rules)
                                                2. Kamus Lokal (id_merchant_dict.json)
                                                3. Nama pos aktif pengguna
                                                               │
                                                               v
                                                      [TransactionDraft]
                                                               │
                                                               v
                                                   [NeoConfirmationSheet]
                                                   • Nominal & Merchant (1-Tap Edit / NeoNumpad)
                                                   • Chip Pos Terpilih (Badge: Memori / Auto-Tebak)
                                                   • CTA Utama: "SIMPAN & POTONG POS"
                                                               │
                                                               v
                                                   [RecordTransactionUseCase]
                                                   • Simpan atomik ke Drift SQLite
                                                   • Latih memori kategori lokal (jika dikoreksi)
                                                   • Update Daily Streak
                                                   • Hapus file foto sementara dari cache
                                                               │
                                                               v
                                                   [Dashboard / Layar Asal]
                                                   • Progress bar menyusut (animasi spring)
                                                   • NeoToast hitam tampil 4 detik + tombol "UNDO"
```

### Flow C: Penyelamatan Pos Jebol (*Overbudget Rescue*)
```text
Transaksi disimpan --> BudgetCalculator mendeteksi sisa pos <= 0
   │
   v
Kartu NeoFolderCard pos berubah warna status MERAH (Signal Crimson)
   │
   v
Banner aksi di EnvelopeDetailScreen / Dashboard:
"Pos Jajan minus Rp 15.000. Mau tambal dari pos lain?"
   │ (Tap "Tambal Pos")
   v
[TransferEnvelopeSheet]
   • Pilih pos sumber yang masih surplus (misal: Pos Makan)
   • Nominal otomatis terisi sesuai nilai minus (bisa diedit)
   │ Tap "PINDAHKAN SALDO" --> [TransferEnvelopeUseCase]
   v
Pos Jajan kembali Rp 0 (aman) tanpa mengubah total anggaran bulanan.
```

### Flow D: Tutup Siklus Gajian, Rollover & Pengingat Backup
```text
Tanggal perangkat >= tanggal gajian siklus baru
   │
   v
Banner Sun Yellow di Dashboard: "Gajian baru tiba! Yuk tutup bulan lalu & klaim sisa hematmu!"
   │
   v
[PeriodRolloverScreen]
   • Tampilkan total sisa penghematan dari pos konsumsi bulan lalu
   • Pilih tujuan Rollover: Celengan Self-Reward atau Pos Tabungan
   • Kartu pengingat ringan: "Sekalian simpan Backup .sakuseru bulan ini?" [Simpan Backup]
   • Tap "KLAIM & MULAI BULAN BARU" --> [ClosePeriodRolloverUseCase]
   │ (Konfeti NeoBut + lanjut alokasi gaji periode baru)
   v
[DashboardScreen] (Periode baru aktif)
```

### Flow E: Backup & Restore Mandiri (Keamanan Data Full Offline)
```text
[SettingsScreen] --> Tap "Backup & Ekspor Data" --> [BackupRestoreSheet]
   │
   ├── [A. Buat Backup (.sakuseru)]
   │      --> BackupRestoreUseCase.exportBackupFile()
   │      --> Generate JSON berversi + checksum SHA-256
   │      --> Buka Android/iOS Share Sheet (simpan ke Drive pribadi / File lokal / WhatsApp)
   │      --> Update app_settings.last_backup_at
   │
   ├── [B. Pulihkan Data (.sakuseru)]
   │      --> Pilih file via file_picker
   │      --> Validasi schema_version & checksum_sha256
   │      --> Dialog konfirmasi NeoBut (info jumlah periode & transaksi yang akan dipulihkan)
   │      --> Restore atomik di SQLite (db.transaction) --> Reload seluruh Riverpod providers
   │
   └── [C. Ekspor Laporan CSV]
          --> Pilih periode --> Generate .csv --> Bagikan via Share Sheet (siap buka di Excel/Sheets)
```

---

## 3. Matriks UI States Lengkap (Anti-Blank Screen, Full Offline)

Setiap layar wajib menangani seluruh *state* berikut menggunakan komponen 100% Custom NeoBut Primitives (`NeoSurface`, `NeoToast`, `NeoButton`):

| Layar | State: **Empty** | State: **Loading / Proses** | State: **Error / Gagal** | State: **Kondisi Khusus (*Edge Case*)** |
| :--- | :--- | :--- | :--- | :--- |
| **`DashboardScreen`** | Belum ada periode aktif -> Kartu *Hero* Sun Yellow: *"Gajian udah masuk? Yuk bagi ke amplop!"* + CTA ke `/payday-setup`. | *Skeleton* `NeoSurface` warna *Warm Sand* mengikuti grid 2 kolom (durasi super singkat dari SQLite). | Banner merah ringan + tombol *"Muat Ulang Database Lokal"*. | Semua pos fleksibel habis -> *Safe-to-Spend* tampil `Rp 0` dengan pesan suportif + tombol *"Atur Ulang Pos"*. |
| **`ReceiptCameraScreen`** | Izin kamera ditolak -> Kartu penjelasan NeoBut + tombol *"Buka Pengaturan HP"* & *"Pilih dari Galeri"*. | *Overlay* `financeAiGlow` dengan animasi garis pindai lokal ($< 1{,}5\text{ detik}$): *"Membaca struk di HP-mu..."* | Foto terlalu buram / teks tidak terbaca -> Buka `NeoConfirmationSheet` dengan fokus ke `NeoNumpad` + tombol *"Foto Ulang"*. | Deteksi *Share Sheet* QRIS dari e-wallet -> Langsung lewati layar kamera, tampilkan *overlay* proses lalu buka `NeoConfirmationSheet`. |
| **`NeoConfirmationSheet`** | Mode manual kosong -> Nominal `Rp 0` langsung aktif di `NeoNumpad`, chip pos harian pertama terpilih. | Indikator mini saat *SpatialLineParser* menyusun baris struk panjang. | Nominal `Rp 0` atau total *split* tidak sama dengan total struk -> Border input berubah `Signal Crimson` + pesan validasi jelas. | `confidence` OCR $0{,}60 - 0{,}84$ -> Tampil badge kuning `financeWarning`: *"Cek angkanya ya, struk agak kurang jelas"*. |
| **`ActivityRecapScreen`** | Belum ada transaksi di periode ini -> Ilustrasi amplop utuh + *"Dompet masih aman terkendali. Yuk catat transaksi pertamamu!"* | 5 baris *skeleton* kartu transaksi. | Pesan error baca SQLite + tombol coba lagi. | Hasil pencarian/filter nihil -> Tampil pesan *"Nggak nemu transaksi yang cocok"* + tombol *"Reset Filter"*. |
| **`SelfRewardScreen`** | Belum punya target hadiah -> Kartu `Coral Pink`: *"Kerja keras butuh apresiasi! Mau nabung buat apa?"* + tombol *"Buat Target"*. | *Skeleton* kartu progres celengan. | Pesan error + tombol coba lagi. | Progres mencapai $100\%$ -> Badge berubah jadi **SIAP KLAIM!** + tombol *"Rayakan & Cairkan"* (konfeti NeoBut). |
| **`BackupRestoreSheet`** | Belum pernah backup -> Badge kuning *"Belum pernah backup — simpan cadangan biar data aman!"*. | Indikator progres saat menyusun JSON / memverifikasi checksum SHA-256. | File rusak / checksum tidak cocok / versi tidak kompatibel -> Modal `Signal Crimson` dengan alasan jelas (database lokal lama tetap utuh). | Pindah HP baru -> Restore berhasil menampilkan ringkasan: *"Berhasil memulihkan X periode dan Y transaksi!"* |

---

## 4. Aturan *Micro-Copy* & *Tactile Feedback* NeoBut

* **Tone of Voice:** Santai, hangat, jelas, dan *zero-guilt*. Hindari istilah akuntansi kaku seperti *"Defisit"*, *"Liabilitas"*, atau *"Kesalahan Validasi"*.
* **Contoh Micro-Copy Siap Pakai:**
  * **Pos Hijau:** *"Masih lega banget, aman buat jajan sehat!"*
  * **Pos Kuning ($\le 25\%$):** *"Pos Jajan tinggal Rp 45.000 buat 5 hari lagi, tahan godaan es kopi dulu ya."*
  * **Pos Merah (*Overbudget*):** *"Ups, pos Jajan kelewatan Rp 12.000. Tenang, bisa ditambal dari pos lain kok."*
  * **Streak Freeze Aktif:** *"Kemarin lupa nyatet? Santai, Streak Freeze menyelamatkan rekor 9 harimu!"*
  * **OCR Kurang Jelas:** *"Struknya agak malu-malu kebaca nih, koreksi cepat di bawah atau foto ulang yuk!"*
  * **Privasi Offline:** *"100% tersimpan di HP-mu. Nggak ada server, nggak ada yang ngintip."*
* **Standar *Feedback* Fisik:**
  * Setiap klik `NeoPressable`: `HapticFeedback.lightImpact()`.
  * Transaksi tersimpan / tombol `Undo` ditekan: `NeoToast` hitam + animasi *spring* pada `NeoProgressBar`.
  * Kunci anggaran bulanan / Target *Self-Reward* tercapai / *Rollover*: `HapticFeedback.mediumImpact()` + konfeti geometris ber-border hitam NeoBut.