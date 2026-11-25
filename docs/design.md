# Design System & Custom Flutter Primitives — NeoBut (Finance Edition)

**Versi:** 1.1 (100% Custom Flutter Primitives — Zero Styled Third-Party UI Libraries)  
**Basis Sistem:** NeoBut — Tactile Neobrutalism UI  
**Filosofi Visual:** *Playful, Tactile, High-Contrast, Zero-Guilt.* Mengubah kecemasan melihat saldo uang menjadi pengalaman fisik yang seru layaknya menyusun amplop warna-warni di atas meja.

---

## 1. Keputusan Arsitektur UI: 100% Custom Primitives

Aplikasi ini **tidak menginstal** `shadcn_flutter`, `HeroUI`, atau memakai styling bawaan Material 3 untuk komponen utama. Seluruh tampilan dibangun di atas **3 Primitif Inti** dan **1 `ThemeExtension`**:

1. **`NeoTheme` (`ThemeExtension<NeoTheme>`)** — Sumber tunggal seluruh token warna, ketebalan border, radius, dan *hard offset shadow*.
2. **`NeoSurface`** — Satu-satunya widget yang boleh menggambar `BoxDecoration` khas Neobrutalisme (border solid hitam + hard shadow tanpa blur).
3. **`NeoPressable`** — Satu-satunya widget yang menangani fisika tekan *tactile* (pergeseran posisi, runtuhnya bayangan, *haptic feedback*, dan area sentuh aksesibel minimal `48x48dp`).

> **Aturan Anti-Duplikasi UI:** Dilarang menulis ulang `Border.all(color: Colors.black, width: 2)` atau `BoxShadow(blurRadius: 0, offset: Offset(4, 4))` secara manual di folder `features/`. Semua layar wajib merakit komponen dari `core/design_system/`.

---

## 2. Token Fondasi & Ekstensi Warna Keuangan

### A. Permukaan & Tinta (DNA NeoBut)
| Token | Nama | Hex | Penggunaan |
| :--- | :--- | :--- | :--- |
| `surfaceCanvas` | **Canvas Cream** | `#FAF7F0` | Latar belakang utama layar (mengurangi silau mata). |
| `surfaceCard` | **Pure White** | `#FFFFFF` | Permukaan kartu pos amplop, *bottom sheet*, dan *modal*. |
| `surfaceMuted` | **Warm Sand** | `#F1EDE4` | Latar input pasif, area rekap sekunder, tombol *disabled*. |
| `inkPrimary` | **Ink Black** | `#121212` | Wajib untuk semua *border*, *hard shadow*, dan teks utama. |
| `inkSecondary` | **Charcoal Ink** | `#4A4A4A` | Subteks, tanggal transaksi, label keterangan. |

### B. Palet Semantik Keuangan (NeoBut + 3 Aksen Ekstensi)
| Token Semantik | Nama Warna | Hex | Penggunaan di SakuSeru |
| :--- | :--- | :--- | :--- |
| `brandPrimary` | **Sun Yellow** *(NeoBut)* | `#FFD426` | CTA utama ("Scan Struk", "Bagi Gaji", tab aktif). |
| `financeSafe` | **Mint Green** *(NeoBut)* | `#22C55E` | Saldo sehat, pemasukan, status pos aman. |
| `financeWarning` | **Warm Amber** *(NeoBut)* | `#FDE047` | Sisa pos $\le 25\%$, status antrean scan offline. |
| `financeOverbudget` | **Signal Crimson** *(Ekstensi)* | `#FF4D6D` | Pos jebol (*overbudget*), aksi hapus (*destructive*). |
| `financeReward` | **Coral Pink** *(NeoBut)* | `#FF6B9D` | Pos *Self-Reward*, target hadiah, perayaan *rollover*. |
| `financeSavings` | **Electric Violet** *(NeoBut)* | `#8B5CF6` | Pos Tabungan, Dana Darurat, *Rollover* akhir bulan. |
| `financeTransport` | **Sky Blue** *(NeoBut)* | `#38BDF8` | Pos Bensin / Transportasi / Tagihan rutin. |
| `financeFood` | **Acid Lime** *(NeoBut)* | `#A3E635` | Pos Makan harian & kebutuhan dapur. |
| `financeSnack` | **Tangerine Pop** *(Ekstensi)* | `#FF922B` | Pos Jajan / Kopi + ikon api *Daily Streak*. |
| `financeAiGlow` | **Cyber Lilac** *(Ekstensi)* | `#E9D5FF` | *Highlight* kartu ekstraksi AI & badge "Tebakan AI". |

### C. Geometri, Border & Hard Elevation
* **Border Width:** `borderThin = 1.5` (badge/chip), `borderStandard = 2.0` (kartu/tombol/input), `borderHeavy = 2.5` (FAB Scan & Hero Card).
* **Radius:** `radiusSm = 8.0`, `radiusMd = 12.0`, `radiusLg = 16.0`, `radiusPill = 999.0`.
* **Elevation (`NeoElevation`):**
  * `none`: `Offset(0, 0)`
  * `sm`: `Offset(2, 2)` (badge, chip, tombol numpad)
  * `md`: `Offset(4, 4)` (kartu amplop, tombol utama, input)
  * `lg`: `Offset(6, 6)` (Hero Safe-to-Spend, Bottom Sheet, FAB)

---

## 3. Tipografi Khusus Finansial (Poppins)

* **Aturan Wajib `tabular-nums`:** Seluruh nominal Rupiah wajib menggunakan widget pembungkus `NeoCurrencyText` yang mengaktifkan `FontFeature.tabularFigures()` dan memformat angka melalui satu utilitas terpusat (`IdrFormatter`).
* **Skala Angka Keuangan:**
  * `currencyHero`: `32px / Bold (700)`, `letterSpacing: -0.5` — Nominal *Safe-to-Spend*.
  * `currencyCard`: `20px / Bold (700)` — Sisa saldo di *Envelope Folder Card*.
  * `currencyRow`: `15px / SemiBold (600)` — Nominal di riwayat transaksi.
  * `currencyPrefix`: `12px / SemiBold (600)` — Prefiks `Rp` yang ringan dan rapi.

---

## 4. Kontrak Abstraksi 3 Primitif Inti (Flutter Blueprint)

API properti komponen mengadopsi ergonomika yang rapi (`variant`, `size`, `elevation`, `tone`) namun 100% dirender secara native oleh Flutter tanpa dependensi eksternal.

### A. Primitif 1: `NeoSurface` (`core/design_system/primitives/neo_surface.dart`)
```dart
enum NeoElevation { none, sm, md, lg }

class NeoSurface extends StatelessWidget {
  final Widget child;
  final Color? color;
  final NeoElevation elevation;
  final double borderRadius;
  final double? borderWidth;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;

  const NeoSurface({
    super.key,
    required this.child,
    this.color,
    this.elevation = NeoElevation.md,
    this.borderRadius = 12.0,
    this.borderWidth,
    this.padding,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    final offset = neo.shadowOffsetFor(elevation);

    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? neo.surfaceCard,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: neo.inkPrimary,
          width: borderWidth ?? neo.borderStandard,
        ),
        boxShadow: offset == Offset.zero
            ? null
            : [
                BoxShadow(
                  color: neo.inkPrimary,
                  offset: offset,
                  blurRadius: 0, // Wajib 0 untuk Hard Shadow NeoBut
                  spreadRadius: 0,
                ),
              ],
      ),
      child: child,
    );
  }
}
```

### B. Primitif 2: `NeoPressable` (`core/design_system/primitives/neo_pressable.dart`)
Menangani seluruh efek tombol "masuk ke dalam" (*tactile press*), *haptic feedback*, dan status *disabled* di satu tempat.

```dart
class NeoPressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? color;
  final NeoElevation elevation;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final bool enableHaptic;

  const NeoPressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.color,
    this.elevation = NeoElevation.md,
    this.borderRadius = 10.0,
    this.padding,
    this.enableHaptic = true,
  });

  @override
  State<NeoPressable> createState() => _NeoPressableState();
}

class _NeoPressableState extends State<NeoPressable> {
  bool _isPressed = false;

  bool get _isDisabled => widget.onTap == null && widget.onLongPress == null;

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    final activeOffset = neo.shadowOffsetFor(widget.elevation);
    final translateOffset = (_isPressed && !_isDisabled)
        ? Offset(activeOffset.dx * 0.75, activeOffset.dy * 0.75)
        : Offset.zero;

    return Semantics(
      button: true,
      enabled: !_isDisabled,
      child: GestureDetector(
        onTapDown: _isDisabled ? null : (_) => setState(() => _isPressed = true),
        onTapUp: _isDisabled ? null : (_) => setState(() => _isPressed = false),
        onTapCancel: _isDisabled ? null : () => setState(() => _isPressed = false),
        onTap: _isDisabled
            ? null
            : () {
                if (widget.enableHaptic) HapticFeedback.lightImpact();
                widget.onTap?.call();
              },
        onLongPress: _isDisabled
            ? null
            : () {
                if (widget.enableHaptic) HapticFeedback.mediumImpact();
                widget.onLongPress?.call();
              },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(translateOffset.dx, translateOffset.dy, 0),
          child: NeoSurface(
            color: _isDisabled ? neo.surfaceMuted : widget.color,
            elevation: (_isPressed || _isDisabled) ? NeoElevation.none : widget.elevation,
            borderRadius: widget.borderRadius,
            padding: widget.padding,
            child: Opacity(opacity: _isDisabled ? 0.55 : 1.0, child: widget.child),
          ),
        ),
      ),
    );
  }
}
```

### C. Primitif 3: `NeoInputShell` (`core/design_system/primitives/neo_input_shell.dart`)
Membungkus `TextField` / `TextFormField` dengan border hitam NeoBut, *focus state* berubah *shadow* menjadi `brandPrimary`, dan *error state* berubah border/badge ke `financeOverbudget`.

---

## 5. Hierarki Komponen Keuangan (Composition Tree)

Semua komponen fitur di bawah ini dibangun dengan **mengkomposisikan** 3 primitif inti (bukan menulis gaya dari nol):

```text
NeoSurface & NeoPressable (Primitif Inti)
 ├── NeoButton               (variant: primary | secondary | reward | danger; size: sm | md | lg)
 ├── NeoScanFab              (56x56 Sun Yellow, Tap = Kamera Struk, Long-Press = Quick Entry)
 ├── NeoIconBadge            (Kotak ikon ber-border hitam + warna kategori + shadow.sm)
 ├── NeoPillChip             (Untuk pemilih kategori 1-tap & filter periode; mendukung ikon ✨ AI)
 ├── NeoProgressBar          (Track tebal 10px ber-border hitam; warna otomatis dari BudgetCalculator)
 ├── NeoFolderCard           (Adaptasi Tabbed Folder Card NeoBut -> Kartu Pos Amplop Bulanan)
 ├── NeoSafeToSpendCard      (Hero card Dashboard warna Sun Yellow / Coral Pink + badge Streak)
 ├── NeoNumpadKey            (Tuts kalkulator mekanikal + tombol pintas +10rb/+25rb/+50rb/+100rb)
 ├── NeoConfirmationSheet    (Bottom Sheet hasil AI scan, 1-tap koreksi kategori, toggle Split Item)
 └── NeoToast                (Banner hitam khas NeoBut + tombol aksi "Undo" warna Sun Yellow)
```

---

## 6. Penambahan Ikonografi Khusus Keuangan

Gaya seragam: *stroke* `2px`, ujung membulat (*rounded cap*), diletakkan di dalam `NeoIconBadge`:
* **Pos Anggaran:** `ic_makan` (*Acid Lime*), `ic_jajan` (*Tangerine Pop*), `ic_bensin` (*Sky Blue*), `ic_self_reward` (*Coral Pink*), `ic_tabungan` (*Electric Violet*), `ic_tagihan` (*Sun Yellow*).
* **Aksi & AI:** `ic_scan_receipt`, `ic_qris_import`, `ic_split_bill`, `ic_ai_sparkle`, `ic_streak_flame`, `ic_transfer_envelope`.

---

## 7. Panduan Motion, Haptic & Tata Letak Layar Inti

* **Button Press:** `80ms ease-out` + `HapticFeedback.lightImpact()`.
* **Saldo Pos Berkurang:** *Progress bar* menyusut dengan animasi *spring* (`SpringSimulation`), diikuti `NeoToast` dengan tombol `Undo` selama 4 detik.
* **Rollover / Capai Target Self-Reward:** Konfeti geometris ber-border hitam (kotak/lingkaran warna NeoBut) + `HapticFeedback.mediumImpact()`.

```text
[1. DASHBOARD UTAMA]                 [2. KONFIRMASI SCAN AI (UNIFIED)]
+-------------------------------+    +-------------------------------+
| Halo, Budi!    [🔥 7] [🔔]    |    | [Preview Struk]   [Foto Ulang]|
| +---------------------------+ |    +-------------------------------+
| | [AMAN HARI INI]           | |    | ✨ Tebakan AI (96% Yakin)     |
| | Rp 72.500                 | |    | Merchant : Kopi Kenangan      |
| | 12 hari menuju gajian     | |    | Nominal  : Rp 28.000   [Edit] |
| +---------------------------+ |    | Tanggal  : Hari ini, 14:20    |
| [⚡ Ketik cepat: "bensin 30k"]|    |                               |
|                               |    | Masuk ke Pos (1-Tap):         |
| Pos Bulan Ini     [+ Pos]     |    | [☕ Jajan✨] [🍱 Makan] [⛽BBM]|
|  ___            ___           |    |                               |
| |65%|          |20%|          |    | [ ] Pecah Item Struk (2 item) |
| +-----------+  +-----------+  |    |                               |
| |[🍱] Makan |  |[☕] Jajan |  |    | +---------------------------+ |
| |Rp 820.000 |  |Rp 80.000  |  |    | |    SIMPAN & POTONG POS    | |
| |[======  ] |  |[==      ] |  |    | +---------------------------+ |
| +-----------+  +-----------+  |    +-------------------------------+
| [Home] [Rekap] [📷] [Reward]  |
+-------------------------------+
```