import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/core/bootstrap/app_bootstrap.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('AppBootstrap.loadDictionary loads bundled id_merchant_dict.json asset', () async {
    final dict = await AppBootstrap.loadDictionary(rootBundle);
    expect(dict.version, 1);
    expect(
      dict.entries.any(
        (e) => e.tag == 'snack_coffee' && e.keywords.contains('kopi kenangan'),
      ),
      isTrue,
    );
    expect(
      dict.entries.any(
        (e) => e.tag == 'fuel_transport' && e.keywords.contains('pertamina'),
      ),
      isTrue,
    );
  });
}
