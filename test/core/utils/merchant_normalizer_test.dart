import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/core/utils/merchant_normalizer.dart';

void main() {
  group('MerchantNormalizer', () {
    test('strips corporate prefixes/suffixes, trailing store codes, and extra whitespace', () {
      expect(MerchantNormalizer.normalize('PT. Indomaret Prisma - T245'), 'indomaret prisma');
      expect(MerchantNormalizer.normalize('  KOPI KENANGAN #0042  '), 'kopi kenangan');
      expect(MerchantNormalizer.normalize('CV. Sederhana TBK'), 'sederhana');
      expect(MerchantNormalizer.normalize('QRIS Pembayaran Warteg Bahari'), 'warteg bahari');
    });

    test('preserves brand dots, ampersands, and single-letter brand tokens', () {
      expect(MerchantNormalizer.normalize('by.U Digital'), 'by.u digital');
      expect(MerchantNormalizer.normalize('Roti O Stasiun'), 'roti o stasiun');
      expect(MerchantNormalizer.normalize('H&M Grand Indonesia'), 'h&m grand indonesia');
    });

    test('splits spaceless corporate prefixes and multi-word ampersands cleanly', () {
      expect(MerchantNormalizer.normalize('PT.Indomaret T245'), 'indomaret');
      expect(MerchantNormalizer.normalize('CV.Sederhana Lintau'), 'sederhana lintau');
      expect(MerchantNormalizer.normalize('Jajan&Kopi'), 'jajan kopi');
    });
  });
}
