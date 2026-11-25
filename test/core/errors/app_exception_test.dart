import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/core/errors/app_exception.dart';

void main() {
  test('AppException subtypes preserve user-facing message', () {
    const AppException err = LedgerIntegrityException('Total rincian tidak cocok.');
    expect(err.message, 'Total rincian tidak cocok.');
    expect(err, isA<LedgerIntegrityException>());
  });

  test('id_merchant_dict.json is valid v1 dictionary with Indonesian tags', () {
    final raw = File('assets/data/id_merchant_dict.json').readAsStringSync();
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    expect(decoded['version'], 1);
    final tags = decoded['category_tags'] as Map<String, dynamic>;
    expect(
      tags.keys,
      containsAll(['fuel_transport', 'snack_coffee', 'food_meals', 'bills_utilities']),
    );
  });
}
