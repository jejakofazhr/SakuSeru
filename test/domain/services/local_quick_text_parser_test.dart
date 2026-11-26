import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/domain/services/local_quick_text_parser.dart';

void main() {
  group('LocalQuickTextParser', () {
    test('parses rb, ribu, k, jt, and juta shorthands using pure integer math', () {
      final r1 = LocalQuickTextParser.tryParse('pertalite 30rb');
      expect(r1?.description, 'pertalite');
      expect(r1?.amount, 30000);

      final r2 = LocalQuickTextParser.tryParse('beli kopi kenangan 28k');
      expect(r2?.description, 'kopi kenangan');
      expect(r2?.amount, 28000);

      final r3 = LocalQuickTextParser.tryParse('makan siang 22.5rb');
      expect(r3?.description, 'makan siang');
      expect(r3?.amount, 22500);

      final r4 = LocalQuickTextParser.tryParse('makan siang 22,5ribu');
      expect(r4?.description, 'makan siang');
      expect(r4?.amount, 22500);

      final r5 = LocalQuickTextParser.tryParse('gaji 1.2jt');
      expect(r5?.description, 'gaji');
      expect(r5?.amount, 1200000);

      final r6 = LocalQuickTextParser.tryParse('tabungan 1,25juta');
      expect(r6?.description, 'tabungan');
      expect(r6?.amount, 1250000);
    });

    test('parses plain dot-grouped Rupiah and preserves brand dots like by.u', () {
      final p1 = LocalQuickTextParser.tryParse('Rp 35.000 parkir');
      expect(p1?.description, 'parkir');
      expect(p1?.amount, 35000);

      final p2 = LocalQuickTextParser.tryParse('35000 parkir');
      expect(p2?.description, 'parkir');
      expect(p2?.amount, 35000);

      final p3 = LocalQuickTextParser.tryParse('IDR 1.500.000 kos');
      expect(p3?.description, 'kos');
      expect(p3?.amount, 1500000);

      final p4 = LocalQuickTextParser.tryParse('by.u 50rb');
      expect(p4?.description, 'by.u');
      expect(p4?.amount, 50000);

      final p5 = LocalQuickTextParser.tryParse('25rb');
      expect(p5?.description, 'Pengeluaran Cepat');
      expect(p5?.amount, 25000);
    });

    test('returns null on empty, non-numeric, zero, negative, or overflow inputs', () {
      expect(LocalQuickTextParser.tryParse(''), isNull);
      expect(LocalQuickTextParser.tryParse('   '), isNull);
      expect(LocalQuickTextParser.tryParse('kopi saja'), isNull);
      expect(LocalQuickTextParser.tryParse('0rb'), isNull);
      expect(LocalQuickTextParser.tryParse('-10rb'), isNull);
      expect(LocalQuickTextParser.tryParse('Rp-25rb'), isNull);
      expect(LocalQuickTextParser.tryParse('bayar -25000'), isNull);
      expect(LocalQuickTextParser.tryParse('999999999jt'), isNull);
      expect(LocalQuickTextParser.tryParse('parkir 35.50'), isNull);
    });

    test('handles item quantities, brand/branch digits, and spaced dash separators accurately',
        () {
      final q1 = LocalQuickTextParser.tryParse('kopi 2 gelas Rp 50.000');
      expect(q1?.amount, 50000);
      expect(q1?.description, 'kopi 2 gelas');

      final q2 = LocalQuickTextParser.tryParse('roti 1 15000');
      expect(q2?.amount, 15000);
      expect(q2?.description, 'roti 1');

      final q3 = LocalQuickTextParser.tryParse('im3 50.000');
      expect(q3?.amount, 50000);
      expect(q3?.description, 'im3');

      final q4 = LocalQuickTextParser.tryParse('Indomaret T245 Rp 35.000');
      expect(q4?.amount, 35000);
      expect(q4?.description, 'Indomaret T245');

      final q5 = LocalQuickTextParser.tryParse('tipe a2k 50rb');
      expect(q5?.amount, 50000);
      expect(q5?.description, 'tipe a2k');

      final q6 = LocalQuickTextParser.tryParse('kopi - 25rb');
      expect(q6?.amount, 25000);
      expect(q6?.description, 'kopi');
    });
  });
}
