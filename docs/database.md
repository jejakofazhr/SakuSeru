# Skema Database Lokal (Drift / SQLite) — SakuSeru

**Versi:** 2.0 (100% Full Offline — Pure SQLite via Drift)  
**Konvensi Utama:**
* **Tanpa Tabel User/Auth Cloud:** Aplikasi langsung berjalan lokal dengan 1 baris konfigurasi pada tabel `app_settings`.
* **ID:** Semua primary key menggunakan `TEXT` berisi `UUID v4` agar aman saat proses *Backup & Restore* lintas perangkat.
* **Nominal Rupiah:** Seluruh nominal uang disimpan sebagai **`INTEGER` dalam satuan Rupiah penuh** (contoh: `25000` untuk Rp 25.000).
* **Timestamp:** Seluruh kolom waktu (`*_at`) disimpan sebagai `INTEGER` (Unix Epoch milidetik dalam UTC) untuk konsistensi lintas zona waktu.
* **Soft Delete:** Transaksi dan pos menggunakan `deleted_at` agar fitur **Undo (4 detik)** di `NeoToast` dan integritas riwayat tetap terjaga.

---

## 1. Entity Relationship Diagram (ERD Lokal)

```text
[app_settings] (1 baris konfigurasi lokal: gajian, streak, biometrik, backup)

[budget_periods] 1 ----< N [envelopes]
       |                        |
       | 1                      | 1
       v N                      v N
 [transactions] 1 ----< N [transaction_splits]

[merchant_category_rules] -----> (Memori koreksi lokal untuk CategoryResolver)
[reward_goals]            <----- (Diisi lewat Rollover akhir bulan)
```

---

## 2. Definisi Tabel SQLite (Referensi Drift Schema)

### A. `app_settings` (Profil & Gamifikasi Lokal)
Hanya memiliki 1 baris (`id = 1`).
```sql
CREATE TABLE app_settings (
  id INTEGER PRIMARY KEY CHECK (id = 1),
  display_name TEXT NOT NULL DEFAULT 'Sobat Saku',
  default_payday_day INTEGER NOT NULL DEFAULT 25 CHECK (default_payday_day BETWEEN 1 AND 31),
  default_monthly_income INTEGER NOT NULL DEFAULT 0,
  current_streak INTEGER NOT NULL DEFAULT 0,
  longest_streak INTEGER NOT NULL DEFAULT 0,
  streak_freezes_left INTEGER NOT NULL DEFAULT 1,
  last_logged_date TEXT, -- Format YYYY-MM-DD (waktu lokal perangkat)
  last_freeze_reset_week TEXT, -- Format YYYY-Www untuk reset 1x freeze/minggu
  biometric_lock_enabled INTEGER NOT NULL DEFAULT 0, -- 0 = FALSE, 1 = TRUE
  last_backup_at INTEGER,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);
```

### B. `budget_periods` (Siklus Gajian Bulanan)
```sql
CREATE TABLE budget_periods (
  id TEXT PRIMARY KEY, -- UUID v4
  label TEXT NOT NULL, -- contoh: "Desember 2026"
  start_date TEXT NOT NULL, -- Format YYYY-MM-DD
  end_date TEXT NOT NULL,   -- Format YYYY-MM-DD
  total_income INTEGER NOT NULL DEFAULT 0,
  is_closed INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  deleted_at INTEGER
);
```

### C. `envelopes` (Pos Anggaran / Amplop)
```sql
CREATE TABLE envelopes (
  id TEXT PRIMARY KEY, -- UUID v4
  period_id TEXT NOT NULL REFERENCES budget_periods(id) ON DELETE CASCADE,
  name TEXT NOT NULL, -- contoh: "Makan", "Jajan & Kopi", "Bensin"
  envelope_type TEXT NOT NULL DEFAULT 'expense' CHECK (envelope_type IN ('expense', 'savings', 'self_reward', 'fixed_bill')),
  icon_key TEXT NOT NULL,    -- contoh: "ic_jajan"
  color_token TEXT NOT NULL, -- contoh: "financeSnack"
  allocated_amount INTEGER NOT NULL DEFAULT 0,
  rollover_in_amount INTEGER NOT NULL DEFAULT 0, -- positif = terima pinjaman/tambahan, negatif = dipinjam pos lain
  include_in_safe_to_spend INTEGER NOT NULL DEFAULT 1, -- 0 untuk Tabungan & Tagihan Tetap
  sort_order INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  deleted_at INTEGER
);
```

### D. `transactions` (Header Transaksi)
```sql
CREATE TABLE transactions (
  id TEXT PRIMARY KEY, -- UUID v4
  period_id TEXT NOT NULL REFERENCES budget_periods(id) ON DELETE CASCADE,
  tx_type TEXT NOT NULL DEFAULT 'expense' CHECK (tx_type IN ('expense', 'income', 'envelope_transfer')),
  merchant_name TEXT NOT NULL,
  total_amount INTEGER NOT NULL CHECK (total_amount > 0),
  payment_method TEXT, -- "QRIS", "Cash", "E-Wallet", "Debit", "Transfer"
  input_source TEXT NOT NULL CHECK (input_source IN ('scan_receipt', 'qris_screenshot', 'quick_text', 'manual')),
  ocr_confidence REAL, -- 0.0 s.d. 1.0 (hanya untuk evaluasi lokal)
  note TEXT,
  occurred_at INTEGER NOT NULL, -- UTC epoch ms
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  deleted_at INTEGER
);
```

### E. `transaction_splits` (Rincian Pos per Transaksi)
Setiap transaksi wajib memiliki minimal 1 baris di tabel ini, sehingga fitur *Split Receipt* sudah didukung sejak hari pertama tanpa migrasi ulang.
```sql
CREATE TABLE transaction_splits (
  id TEXT PRIMARY KEY, -- UUID v4
  transaction_id TEXT NOT NULL REFERENCES transactions(id) ON DELETE CASCADE,
  envelope_id TEXT NOT NULL REFERENCES envelopes(id) ON DELETE RESTRICT,
  amount INTEGER NOT NULL CHECK (amount > 0),
  item_summary TEXT, -- contoh: "Pertalite 3L" atau "Kopi Susu"
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  deleted_at INTEGER
);
```

### F. `merchant_category_rules` (Otak Belajar Lokal)
Menyimpan riwayat kebiasaan pengguna. Jika pengguna pernah menetapkan `"alfamart"` ke pos `"Jajan"`, aturan ini diprioritaskan pada scan atau ketikan berikutnya.
```sql
CREATE TABLE merchant_category_rules (
  id TEXT PRIMARY KEY,
  normalized_merchant TEXT NOT NULL UNIQUE, -- lowercase & trimmed, contoh: "kopi kenangan"
  preferred_envelope_name TEXT NOT NULL,    -- menggunakan nama pos agar tetap terbaca lintas periode gajian baru
  match_count INTEGER NOT NULL DEFAULT 1,
  updated_at INTEGER NOT NULL
);
```

### G. `reward_goals` (Celengan Self-Reward)
```sql
CREATE TABLE reward_goals (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL, -- contoh: "Tiket Konser" atau "Sepatu Lari"
  icon_key TEXT NOT NULL,
  target_amount INTEGER NOT NULL CHECK (target_amount > 0),
  saved_amount INTEGER NOT NULL DEFAULT 0,
  is_achieved INTEGER NOT NULL DEFAULT 0,
  achieved_at INTEGER,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  deleted_at INTEGER
);
```

---

## 3. Indeks Wajib (Performa Query Instan)

```sql
CREATE INDEX idx_envelopes_period ON envelopes(period_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_transactions_period_date ON transactions(period_id, occurred_at DESC) WHERE deleted_at IS NULL;
CREATE INDEX idx_splits_tx ON transaction_splits(transaction_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_splits_envelope ON transaction_splits(envelope_id) WHERE deleted_at IS NULL;
```

---

## 4. Format File Backup Mandiri (`.sakuseru`)

File backup adalah dokumen JSON berversi yang menyimpan seluruh tabel di atas agar mudah dipulihkan di HP baru:

```json
{
  "schema_version": 1,
  "app_version": "1.0.0",
  "exported_at_utc": "2026-11-26T14:30:00Z",
  "checksum_sha256": "<hash_isi_tables>",
  "tables": {
    "app_settings": [ ... ],
    "budget_periods": [ ... ],
    "envelopes": [ ... ],
    "transactions": [ ... ],
    "transaction_splits": [ ... ],
    "merchant_category_rules": [ ... ],
    "reward_goals": [ ... ]
  }
}
```
*Aturan Restore:* Proses impor wajib memvalidasi `schema_version` dan `checksum_sha256` terlebih dahulu, lalu menimpa database lokal di dalam **satu transaksi SQLite atomik** sehingga data tidak pernah rusak separuh jika proses terhenti.

---

## 5. Rumus Logika Bisnis Inti (`BudgetCalculator`)

### A. Sisa Saldo Pos (*Envelope Remaining*)
Untuk setiap pos $i$ pada periode aktif:
$$S_i = (A_i + R_i) - \sum_{k} E_{i,k}$$
di mana $A_i$ adalah `allocated_amount`, $R_i$ adalah `rollover_in_amount`, dan $E_{i,k}$ adalah jumlah nominal `transaction_splits` aktif (`deleted_at IS NULL`) pada pos $i$.

### B. Indikator Kesehatan Pos (*Envelope Health*)
Dengan batas efektif $L_i = A_i + R_i$ dan rasio sisa $p_i = \frac{S_i}{L_i}$:
* **Hijau (`financeSafe`):** $p_i > 0{,}25$
* **Kuning (`financeWarning`):** $0 < p_i \le 0{,}25$
* **Merah (`financeOverbudget`):** $S_i \le 0$

### C. Safe-to-Spend Hari Ini
Hanya menjumlahkan pos fleksibel (`include_in_safe_to_spend = 1`):
$$\text{SafeToSpend}_{\text{hari ini}} = \max\left(0,\ \left\lfloor \frac{\sum_{i \in \text{Fleksibel}} S_i}{D_{\text{sisa}}} \right\rfloor\right)$$
di mana $D_{\text{sisa}} = \max(1,\ (\text{end\_date} - \text{hari\_ini}) + 1)$.