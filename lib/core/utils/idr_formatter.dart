/// Pure integer Rupiah formatter (`docs/coding-rules.md` §4).
///
/// Uses integer string/division arithmetic only (never `double`) and renders
/// Unicode minus (`\u2212`) before `Rp` on negative overbudget balances.
abstract final class IdrFormatter {
  static const String unicodeMinus = '\u2212';

  /// Formats the absolute magnitude of [amount] with Indonesian dot separators
  /// (`0` -> `'0'`, `-30000` -> `'30.000'`, `1500000` -> `'1.500.000'`).
  static String formatDigits(int amount) {
    final raw = amount < 0 ? amount.toString().substring(1) : amount.toString();
    if (raw.length <= 3) return raw;

    final buffer = StringBuffer();
    final firstGroupLen = raw.length % 3;
    if (firstGroupLen > 0) {
      buffer.write(raw.substring(0, firstGroupLen));
    }
    for (int i = firstGroupLen; i < raw.length; i += 3) {
      if (buffer.isNotEmpty) buffer.write('.');
      buffer.write(raw.substring(i, i + 3));
    }
    return buffer.toString();
  }

  /// Formats [amount] as full Indonesian Rupiah (`'Rp 72.500'`, `'−Rp 30.000'`).
  static String format(int amount, {bool withSpace = true}) {
    final sign = amount < 0 ? unicodeMinus : '';
    final sep = withSpace ? ' ' : '';
    return '${sign}Rp$sep${formatDigits(amount)}';
  }

  /// Formats [amount] in compact Indonesian shorthand (`'Rp 50rb'`, `'Rp 1,5jt'`, `'−Rp 30rb'`).
  static String formatCompact(int amount) {
    final sign = amount < 0 ? unicodeMinus : '';
    final abs = amount.abs();

    if (abs >= 1000000000) {
      final whole = abs ~/ 1000000000;
      final twoDecimals = (abs % 1000000000) ~/ 10000000;
      return '${sign}Rp ${_withCommaFraction(whole, twoDecimals)}M';
    }
    if (abs >= 1000000) {
      final whole = abs ~/ 1000000;
      final twoDecimals = (abs % 1000000) ~/ 10000;
      return '${sign}Rp ${_withCommaFraction(whole, twoDecimals)}jt';
    }
    if (abs >= 1000) {
      final whole = abs ~/ 1000;
      final oneDecimal = (abs % 1000) ~/ 100;
      if (oneDecimal == 0) {
        return '${sign}Rp ${whole}rb';
      }
      return '${sign}Rp $whole,${oneDecimal}rb';
    }
    return '${sign}Rp $abs';
  }

  static String _withCommaFraction(int whole, int twoDecimals) {
    if (twoDecimals == 0) return '$whole';
    final padded = twoDecimals.toString().padLeft(2, '0');
    final trimmed = padded.endsWith('0') ? padded.substring(0, 1) : padded;
    return '$whole,$trimmed';
  }
}
