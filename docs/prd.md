# Product Requirements Document (PRD) — SakuSeru

**Versi:** 2.0 (100% Full Offline Edition — Zero Server, Zero API Cost)  
**Platform:** Mobile (Android & iOS — Flutter)  
**Design System:** NeoBut — Tactile Neobrutalism UI (Finance Edition, 100% Custom Primitives)  
**Mesin Scan & Kategorisasi:** 100% On-Device (Google ML Kit OCR + Spatial Line Parser + Local CategoryResolver)

---

## 1. Ringkasan Eksekutif & Visi Produk

**Masalah Utama:**  
Mayoritas pekerja muda (usia 20–32 tahun) gagal mencatat keuangan karena aplikasi akuntansi terasa kaku, memicu rasa bersalah (*financial guilt*), mengharuskan pendaftaran akun, dan bergantung pada koneksi internet.

**Visi Produk:**  
Menjadikan pengelolaan gaji bulanan (*envelope budgeting*) dan pencatatan pengeluaran semudah memotret struk atau meneruskan *screenshot* QRIS, berjalan **100% offline dengan privasi penuh di perangkat pengguna**, serta terasa seru melalui estetika **Tactile Neobrutalism (NeoBut)**.

**Keunggulan Strategis Full Offline:**
* **Tanpa Login & Tanpa Hambatan:** Pengguna mengunduh aplikasi, langsung masuk ke *Ritual Gajian*, dan bisa mencatat transaksi pertama dalam kurang dari 60 detik.
* **Privasi Mutlak:** Seluruh data transaksi dan foto struk tidak pernah meninggalkan perangkat pengguna.
* **Biaya Operasional Rp 0:** Tidak ada biaya server, *database cloud*, maupun token API AI sehingga aplikasi bebas dari batasan kuota scan harian/bulanan.

---

## 2. Keputusan Arsitektur & Desain Terkunci

| Aspek | Keputusan Final (v2.0) | Referensi Dokumen |
| :--- | :--- | :--- |
| **Mobile Framework** | Flutter (Dart 3+) + Riverpod 2.x | `docs/Arsitektur.md` |
| **UI System** | 100% Custom Primitives (`NeoTheme`, `NeoSurface`, `NeoPressable`) tanpa *styled UI library* eksternal | `docs/Design.md` |
| **Database** | 100% Lokal menggunakan **Drift (SQLite)** di perangkat | `docs/Database_Schema.md` |
| **Scan Struk & QRIS** | **On-Device OCR (Google ML Kit)** + *Spatial Line Parser* (Dart murni) + Kamus Merchant Indonesia + Memori Koreksi Pengguna | `docs/AI_Receipt_Pipeline.md` |
| **Keamanan Data** | Kunci Biometrik/PIN lokal + **Backup & Restore Mandiri** (ekspor/impor file `.sakuseru` & CSV) | `docs/Arsitektur.md` |

---

## 3. Metrik Keberhasilan (KPIs — Evaluasi Lokal & Uji Beta)

| Metrik | Target | Definisi Pengukuran |
| :--- | :--- | :--- |
| **Time-to-First-Transaction** | $< 60\text{ detik}$ | Waktu dari pertama kali buka aplikasi (tanpa login) hingga selesai atur gaji dan mencatat 1 transaksi. |
| **Kecepatan Scan Struk Offline** | $< 1{,}5\text{ detik}$ | Waktu dari foto diambil hingga layar konfirmasi 1-tap tampil di perangkat. |
| **Akurasi Ekstraksi Nominal & Kategori** | $\ge 80\%$ (awal) $\rightarrow$ $\ge 92\%$ (minggu ke-4) | Akurasi meningkat otomatis seiring bertambahnya memori koreksi di `merchant_category_rules`. |
| **Stabilitas Offline** | $100\%$ fitur berjalan | Seluruh alur inti berjalan tanpa error dalam mode pesawat (*Airplane Mode*). |

---

## 4. Batasan Ruang Lingkup (MVP vs. Pasca-MVP)

### Masuk Ruang Lingkup MVP (Phase 1 — Full Offline)
1. **Ritual Gajian & Pos Amplop (*Envelopes*):** Tanpa layar login; langsung atur nominal gaji, tanggal gajian (1–31), dan alokasi pos lewat preset (misal 50/30/20) atau kustom (*Makan, Jajan, Bensin, Self-Reward, Tabungan, Tagihan*).
2. **Dashboard *Safe-to-Spend*:** Menampilkan batas aman belanja hari ini, kartu pos berbentuk `NeoFolderCard` dengan indikator Hijau/Kuning/Merah, serta fitur **"Pinjam dari Pos Lain"** saat *overbudget*.
3. **Unified Transaction Entry (100% Offline, 1 Pintu):**
   * **Scan Struk Fisik & Screenshot QRIS:** Menggunakan Google ML Kit + *Spatial Line Parser* (mendukung *Share Sheet* langsung dari aplikasi e-wallet/m-banking).
   * **Quick Entry Teks Natural:** Ketik `"pertalite 30rb"` atau `"kopi 22k"` langsung terpisah nominal dan posnya secara instan ($< 20\text{ms}$).
   * **Input Manual Cepat:** `NeoNumpad` mekanikal + tombol pintas nominal (`+10rb`, `+25rb`, `+50rb`, `+100rb`).
   * **Layar Konfirmasi 1-Tap (`NeoConfirmationSheet`):** Koreksi nominal/kategori dalam 1 ketukan sekaligus melatih memori lokal.
4. **Gamifikasi Inti:** *Daily Streak* (dengan $1\times$ *Streak Freeze* per minggu) dan Target Celengan *Self-Reward* yang bisa diisi lewat tombol *Rollover* sisa pos di akhir periode gajian.
5. **Keamanan & Backup Mandiri:** Kunci Biometrik/PIN lokal, fitur **Backup & Restore** ke 1 file `.sakuseru` (bisa disimpan pengguna ke penyimpanan internal / Google Drive pribadi / WhatsApp), serta ekspor riwayat ke **CSV**.

### Di Luar Ruang Lingkup MVP (Phase 2 — Opsional Masa Depan)
* *On-Device SLM* (model bahasa mini lokal seperti Gemma via MediaPipe) sebagai *plugin* tambahan untuk *Split Receipt* struk supermarket super panjang.
* *Monthly Recap Story* interaktif bergaya *story cards*.
* Ekspor laporan bulanan berformat PDF bergaya NeoBut.
* Tema warna tambahan atau kustomisasi ikon ekstra.

---

## 5. Kebutuhan Non-Fungsional

* **Zero Network Requirement:** Aplikasi tidak meminta izin internet untuk fitur inti dan tidak mengirimkan data telemetri keuangan apa pun ke luar perangkat.
* **Responsivitas UI:** Interaksi lokal selesai dalam $< 50\text{ms}$; proses OCR ML Kit + parsing spasial selesai dalam $< 1{,}5\text{ detik}$ pada HP Android kelas menengah.
* **Ukuran Aplikasi Ringan:** Target ukuran APK rilis $\le 35\text{ MB}$ (ML Kit teks Latin ringan tanpa bundel model LLM ratusan megabita).
* **Integritas Nominal:** Seluruh nilai uang disimpan sebagai integer penuh Rupiah (`int`/`INTEGER`) tanpa angka desimal *floating-point*.