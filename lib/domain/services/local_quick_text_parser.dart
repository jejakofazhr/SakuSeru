class QuickTextParseResult {
  final String description;
  final int amount;

  const QuickTextParseResult({
    required this.description,
    required this.amount,
  });
}

/// Instant (`<20ms`) pure-integer parser for Indonesian natural quick-entry strings
/// such as `"pertalite 30rb"`, `"makan siang 22.5rb"`, or `"Rp 35.000 parkir"`
/// (`docs/ocr-pipeline.md` §5).
abstract final class LocalQuickTextParser {
  static const int maxAmount = 999999999999;
  static const String defaultDescription = 'Pengeluaran Cepat';

  static final RegExp _negativeNumber = RegExp(
    r'(?:^|\s)-(?:\d|(?:rp\.?|idr)\s*\d)|(?:^|\s)(?:rp\.?|idr)\s*-\s*\d',
    caseSensitive: false,
  );

  static final RegExp _suffixedAmount = RegExp(
    r'(?<![a-z0-9])(?<!\d[.,])(?:(rp\.?|idr)\s*)?(\d+)(?:[.,](\d+))?\s*(juta|jt|ribu|rb|k)(?![a-z0-9])(?![.,]\d)',
    caseSensitive: false,
  );

  static final RegExp _plainAmount = RegExp(
    r'(?<![a-z0-9])(?<!\d[.,])(?:(rp\.?|idr)\s*)?(\d{1,3}(?:[.,]\d{3})+|\d+)(?:[.,]00)?(?![a-z0-9])(?![.,]\d)',
    caseSensitive: false,
  );

  static final RegExp _edgePunctuation = RegExp(r'^[\s\-:,/]+|[\s\-:,/]+$');

  static const Set<String> _fillerBoundaryWords = <String>{
    'beli',
    'buat',
    'bayar',
    'pakai',
    'pake',
    'di',
    'tadi',
    'untuk',
  };

  static QuickTextParseResult? tryParse(String rawInput) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) return null;
    if (_negativeNumber.hasMatch(trimmed)) return null;

    int? parsedAmount;
    int? matchStart;
    int? matchEnd;

    final suffixMatches = _suffixedAmount.allMatches(trimmed).toList();
    if (suffixMatches.isNotEmpty) {
      RegExpMatch? bestSuffix;
      int? bestAmount;
      int bestScore = -1;
      for (final m in suffixMatches) {
        final value = _parseSuffixedMatch(m);
        if (value == null) return null;
        final score = m.group(1) != null ? 2 : 1;
        if (score >= bestScore) {
          bestScore = score;
          bestSuffix = m;
          bestAmount = value;
        }
      }
      parsedAmount = bestAmount;
      matchStart = bestSuffix?.start;
      matchEnd = bestSuffix?.end;
    } else {
      final plainMatches = _plainAmount.allMatches(trimmed).toList();
      RegExpMatch? bestPlain;
      int? bestAmount;
      int bestScore = -1;
      for (final m in plainMatches) {
        final value = _parsePlainMatch(m);
        if (value == null) continue;
        final rawNum = m.group(2)!;
        final int score;
        if (m.group(1) != null) {
          score = 3;
        } else if (rawNum.contains('.') || rawNum.contains(',')) {
          score = 2;
        } else if (value >= 100) {
          score = 1;
        } else {
          score = 0;
        }
        if (score >= bestScore) {
          bestScore = score;
          bestPlain = m;
          bestAmount = value;
        }
      }
      parsedAmount = bestAmount;
      matchStart = bestPlain?.start;
      matchEnd = bestPlain?.end;
    }

    if (parsedAmount == null || parsedAmount <= 0 || matchStart == null || matchEnd == null) {
      return null;
    }

    final remainingRaw =
        '${trimmed.substring(0, matchStart)} ${trimmed.substring(matchEnd)}'
            .replaceAll(_edgePunctuation, '')
            .trim();

    final description = _cleanDescription(remainingRaw);
    return QuickTextParseResult(
      description: description.isEmpty ? defaultDescription : description,
      amount: parsedAmount,
    );
  }

  static int? _parseSuffixedMatch(RegExpMatch match) {
    final whole = int.tryParse(match.group(2)!);
    if (whole == null) return null;

    final suffix = match.group(4)!.toLowerCase();
    final isMillions = suffix == 'jt' || suffix == 'juta';
    final multiplier = isMillions ? 1000000 : 1000;
    final maxFracDigits = isMillions ? 6 : 3;

    int fracScaled = 0;
    final fracRaw = match.group(3);
    if (fracRaw != null && fracRaw.isNotEmpty) {
      final normalizedFrac = fracRaw.length > maxFracDigits
          ? fracRaw.substring(0, maxFracDigits)
          : fracRaw.padRight(maxFracDigits, '0');
      final parsedFrac = int.tryParse(normalizedFrac);
      if (parsedFrac == null) return null;
      fracScaled = parsedFrac;
    }

    if (whole > (maxAmount - fracScaled) ~/ multiplier) {
      return null;
    }
    final total = whole * multiplier + fracScaled;
    return total > 0 ? total : null;
  }

  static int? _parsePlainMatch(RegExpMatch match) {
    final digitsOnly = match.group(2)!.replaceAll('.', '').replaceAll(',', '');
    final value = int.tryParse(digitsOnly);
    if (value == null || value <= 0 || value > maxAmount) {
      return null;
    }
    return value;
  }

  static String _cleanDescription(String raw) {
    if (raw.isEmpty) return '';
    final words = raw.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

    while (words.isNotEmpty && _fillerBoundaryWords.contains(words.first.toLowerCase())) {
      words.removeAt(0);
    }
    while (words.isNotEmpty && _fillerBoundaryWords.contains(words.last.toLowerCase())) {
      words.removeLast();
    }

    return words.join(' ').replaceAll(_edgePunctuation, '').trim();
  }
}
