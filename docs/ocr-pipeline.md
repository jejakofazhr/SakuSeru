# Spesifikasi Pipeline On-Device OCR, Spatial Parser & Kategorisasi Lokal

**Versi:** 2.0 (100% Full Offline — Zero Cloud API, Zero Quota Limit)  
**Mesin OCR:** Google ML Kit Text Recognition (`google_mlkit_text_recognition`, skrip Latin)  
**Target Latensi End-to-End:** $< 1{,}5\text{ detik}$ pada HP Android kelas menengah

---

## 1. Filosofi Desain Mesin Offline

Alih-alih mengirim gambar ke server Cloud AI, SakuSeru memadukan **3 kecerdasan lokal ringan** yang berjalan 100% di HP pengguna:
1. **Google ML Kit OCR:** Membaca seluruh teks beserta koordinat posisi `(left, top, right, bottom)` dari struk fisik maupun *screenshot* QRIS/m-banking.
2. **Spatial Line Parser (Pure Dart):** Mengelompokkan blok teks berdasarkan kesejajaran sumbu vertikal ($Y$) sehingga nama barang di sisi kiri terpasang akurat dengan harganya di sisi kanan, lalu mencari nominal *Grand Total* menggunakan heuristik struk Indonesia.
3. **3-Tier Local `CategoryResolver`:** Memetakan transaksi ke pos milik pengguna dengan urutan prioritas **Memori Koreksi Pengguna $\rightarrow$ Kamus Merchant Indonesia $\rightarrow$ Pencocokan Kata Kunci Pos**.

---

## 2. Alur End-to-End Pipeline Offline

```text
[1. Kamera Struk]  ──┐
                     ├─▶ ImagePreprocessor (EXIF fix, Resize <= 1280px, Grayscale opsional)
[2. Share QRIS]    ──┘          │
                                v
                 Google ML Kit TextRecognizer (On-Device)
                   (Output: TextBlocks + BoundingBox X,Y)
                                │
                                v
               SpatialLineParser (Kelompokkan baris per sumbu Y)
                • Deteksi Merchant (baris atas / pola QRIS)
                • Deteksi Grand Total (abaikan Kembali/Saldo/No.Ref)
                • Deteksi Tanggal & Metode Bayar (QRIS/Cash/GoPay/dll.)
                                │
[3. Quick Text] ──▶ LocalQuickTextParser (Regex "pertalite 30rb")
                                │
                                v
               CategoryResolver (3-Tier Local Engine)
               Tier 1: merchant_category_rules (SQLite)
               Tier 2: assets/data/id_merchant_dict.json
               Tier 3: Pencocokan nama pos aktif pengguna
                                │
                                v
                        TransactionDraft
                                │
                                v
                NeoConfirmationSheet (1-Tap Confirm / Edit)
                                │
                                v
                    RecordTransactionUseCase (Single Door)
```

---

## 3. Cara Kerja `SpatialLineParser` (Heuristik Struk & QRIS Indonesia)

OCR biasa sering mengacaukan urutan kolom kiri dan kanan. `SpatialLineParser` menyelesaikan ini dengan algoritma koordinat:

### A. Rekonstruksi Baris Horizontal
1. Ambil seluruh `TextLine` dari hasil ML Kit beserta titik tengah vertikalnya:
   $$y_{\text{center}} = \frac{\text{top} + \text{bottom}}{2}$$
2. Kelompokkan dua elemen ke dalam **satu baris logis yang sama** jika selisih vertikalnya memenuhi toleransi:
   $$|y_{a} - y_{b}| \le 0{,}6 \times \min(h_a, h_b)$$
   di mana $h$ adalah tinggi kotak teks (*bounding box height*).
3. Di dalam setiap baris logis, urutkan elemen dari kiri ke kanan berdasarkan koordinat `left` ($X$).

### B. Ekstraksi Nominal Rupiah Indonesia
Regex normalisasi nominal menangani variasi kasir dan *e-wallet* Indonesia:
* Pola yang dikenali: `Rp 28.000`, `Rp28.000,00`, `28,000`, `28.000`, `IDR 28.000`.
* Angka sen `,00` atau `.00` di akhir dibuang, lalu pemisah ribuan (`.` atau `,`) dihapus menjadi `int` (`28000`).
* **Filter Anti Salah Baca:** Abaikan angka yang panjangnya $> 9$ digit (biasanya Nomor Referensi, Nomor Struk, NPWP, atau Nomor Telepon).

### C. Pemilihan *Grand Total* (Skor Heuristik)
Setiap baris yang mengandung angka nominal diberi bobot skor:
* **Skor Positif Tinggi (Struk Fisik):** Mengandung kata kunci `TOTAL`, `GRAND TOTAL`, `TOTAL BAYAR`, `TOTAL BELANJA`, `JUMLAH BAYAR`, `TAGIHAN`, `NET TOTAL` (terutama jika ukuran font/tinggi kotak lebih besar dari rata-rata).
* **Skor Positif Tinggi (Screenshot QRIS / M-Banking):** Mengandung `TOTAL PEMBAYARAN`, `NOMINAL`, `PEMBAYARAN BERHASIL`, `TRANSAKSI BERHASIL`, atau angka besar dengan prefiks `Rp` yang berada tepat di bawah teks `Berhasil` / `Sukses`.
* **Daftar Abai (*Blacklist*):** Baris yang mengandung `KEMBALI`, `KEMBALIAN`, `CHANGE`, `TUNAI`, `CASH`, `SALDO`, `POIN`, `DISKON`, `HEMAT`, `PPN`, `PB1`, `NO REF`, `ADMIN` (kecuali dijumlahkan ke total).
* Jika tidak ada kata kunci total yang jelas, ambil **nominal valid terbesar** pada sepertiga bagian bawah struk (untuk struk kertas) atau nominal dengan ukuran *bounding box* paling besar (untuk *screenshot* QRIS).

### D. Ekstraksi Nama *Merchant*
* **Mode Struk Fisik:** Ambil 1–2 baris teks non-angka paling atas yang bukan kata umum (abaikan kata seperti `SELAMAT DATANG`, `STRUK`, `RECEIPT`, `PT.`, `CV.`, alamat jalan `JL.`, atau nomor telepon).
* **Mode Screenshot QRIS:** Cari label teks tepat setelah kata kunci `Penerima`, `Merchant`, `Bayar ke`, `Kepada`, `Tujuan`, atau `Pembayaran ke`.

---

## 4. Mesin Kategorisasi 3 Lapis (`CategoryResolver`)

Setiap transaksi yang berhasil diekstrak dipetakan ke `envelopeId` milik pengguna melalui tiga tingkat prioritas berurutan:

| Prioritas | Sumber Data | Cara Kerja | Skor Keyakinan (`confidence`) |
| :--- | :--- | :--- | :--- |
| **Tier 1 (Tertinggi)** | **Memori Pengguna (`merchant_category_rules`)** | Mencocokkan `MerchantNormalizer.normalize(merchantName)` ke riwayat koreksi pengguna di SQLite. | `0.98` (Badge: *Memori Kamu*) |
| **Tier 2** | **Kamus Merchant Indonesia (`id_merchant_dict.json`)** | Mencocokkan nama merchant & teks item terhadap kamus lokal terkurasi (SPBU, minimarket, kedai kopi, ojol, restoran, apotek, utilitas) lalu memetakan *tag* semantik ke nama pos aktif pengguna. | `0.85` (Badge: *Auto-Tebak*) |
| **Tier 3 (Fallback)** | **Pencocokan Nama Pos Aktif** | Jika pengguna mengetik/memindai kata yang langsung sama dengan nama pos buatannya sendiri (misal pos `"Skincare"` atau `"Kucing"`), langsung cocokkan. Jika tetap nihil, pilih pos harian pertama dengan status minta konfirmasi. | `0.50` (Badge kuning: *Pilih Pos*) |

### Contoh Struktur Kamus Lokal (`assets/data/id_merchant_dict.json`)
```json
{
  "version": 1,
  "category_tags": {
    "fuel_transport": {
      "envelope_aliases": ["bensin", "bbm", "transport", "transportasi", "ojol", "parkir"],
      "keywords": ["pertamina", "spbu", "pertalite", "pertamax", "shell", "bp akr", "vivo", "gojek", "grab", "maxim", "bluebird", "kai", "krl", "mrt", "transjakarta", "tol", "e-toll", "parkir"]
    },
    "snack_coffee": {
      "envelope_aliases": ["jajan", "kopi", "nongkrong", "ngopi", "cemilan", "snack"],
      "keywords": ["kopi kenangan", "fore", "janji jiwa", "tomoro", "starbucks", "point coffee", "mixue", "chatime", "haus", "holland bakery", "roti o", "es krim", "boba", "matcha", "latte", "americano"]
    },
    "food_meals": {
      "envelope_aliases": ["makan", "makanan", "kuliner", "dapur", "sembako", "groceries"],
      "keywords": ["warteg", "padang", "geprek", "mie gacoan", "bakso", "soto", "nasi goreng", "hokben", "kfc", "mcd", "solaria", "richeese", "superindo", "hypermart", "sayurbox", "beras", "telur"]
    },
    "bills_utilities": {
      "envelope_aliases": ["tagihan", "listrik", "internet", "pulsa", "kos", "rutin"],
      "keywords": ["pln", "token listrik", "pdam", "indihome", "biznet", "myrepublic", "telkomsel", "xl", "indosat", "by.u", "bpjs", "netflix", "spotify"]
    }
  }
}
```

---

## 5. Parser Cepat Input Teks Lokal (`LocalQuickTextParser`)

Menangani input kilat di kolom Dashboard seperti `"pertalite 30rb"`, `"kopi kenangan 28k"`, `"makan siang 22.5rb"`, atau `"35000 parkir"`:
1. **Ekstrak Nominal:** Mendukung akhiran `rb`, `ribu`, `k`, `jt`, `juta` serta pemisah titik/koma (`22.5rb` $\rightarrow$ `22500`, `1.5jt` $\rightarrow$ `1500000`, `30k` $\rightarrow$ `30000`).
2. **Ekstrak Keterangan/Merchant:** Sisa teks setelah angka nominal dan kata hubung umum (`beli`, `buat`, `bayar`, `pakai`, `pake`, `di`, `tadi`) dibersihkan.
3. **Pencocokan Kategori:** Masuk langsung ke `CategoryResolver` (Tier 1 $\rightarrow$ Tier 2 $\rightarrow$ Tier 3).
4. **Latensi:** $< 20\text{ms}$, 100% *offline*, tanpa batas penggunaan.

---

## 6. Perilaku UI Berdasarkan Ambang Keyakinan (*Confidence*)

| Skor `confidence` | Perilaku di `NeoConfirmationSheet` |
| :--- | :--- |
| $\ge 0{,}85$ | Nominal & pos terpilih otomatis dengan badge hijau/lilac. Pengguna cukup **1-Tap "SIMPAN"**. |
| $0{,}60 \le c < 0{,}85$ | Nominal & pos terisi, tampil badge kuning `financeWarning`: *"Cek angka & posnya ya, struk agak kurang jelas"*. |
| $< 0{,}60$ atau nominal `0` | Form nominal langsung fokus ke `NeoNumpad` dengan pesan santai: *"Struknya agak susah kebaca nih, ketik angkanya langsung yuk!"* + tombol *"Foto Ulang"*. |

---

## 7. Jalur Ekspansi Masa Depan (Phase 2 — Opsional)

Karena seluruh UI dan *UseCase* hanya mengenal kontrak `IReceiptExtractor`, di masa depan SakuSeru dapat menambahkan **Mode Cerdas Opsional (*On-Device SLM*, misal Gemma via MediaPipe)** sebagai file unduhan tambahan bagi pengguna HP berspesifikasi tinggi yang menginginkan pemecahan item (*Split Receipt*) otomatis pada struk supermarket panjang—tanpa mengubah arsitektur dasar dan tetap 100% *offline*.