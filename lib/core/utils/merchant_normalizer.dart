/// Deterministic Indonesian merchant name normalizer (`docs/ocr-pipeline.md` §4).
abstract final class MerchantNormalizer {
  static final RegExp _internalDot = RegExp(r'(?<=[a-z0-9])\.(?=[a-z0-9])');
  static final RegExp _internalAmp = RegExp(r'(?<=[a-z0-9])&(?=[a-z0-9])');
  static final RegExp _nonAlnum = RegExp(r'[^a-z0-9\u0001\u0002]+');
  static final RegExp _trailingBranchCode = RegExp(r'^[a-z]?\d{3,}$');

  static const Set<String> _leadingCorporateNoise = <String>{
    'pt',
    'cv',
    'ud',
    'pd',
    'tbk',
    'qris',
    'pembayaran',
    'merchant',
  };

  static const Set<String> _trailingCorporateNoise = <String>{
    'tbk',
    'pt',
    'cv',
  };

  static String normalize(String raw) {
    if (raw.trim().isEmpty) return '';

    final lowered = raw
        .trim()
        .toLowerCase()
        .replaceAll(_internalDot, '\u0001')
        .replaceAll(_internalAmp, '\u0002')
        .replaceAll(_nonAlnum, ' ')
        .replaceAll('\u0001', '.')
        .replaceAll('\u0002', '&')
        .trim();

    if (lowered.isEmpty) return '';

    final tokens = lowered.split(RegExp(r'\s+')).toList();

    while (tokens.length > 1 && _leadingCorporateNoise.contains(tokens.first)) {
      tokens.removeAt(0);
    }

    while (tokens.length > 1 &&
        (_trailingCorporateNoise.contains(tokens.last) ||
            _trailingBranchCode.hasMatch(tokens.last))) {
      tokens.removeLast();
    }

    return tokens.join(' ');
  }
}
