import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('pubspec.yaml contains zero forbidden cloud, HTTP, or third-party UI packages', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final forbidden in <String>[
      'supabase',
      'firebase_',
      'http:',
      'dio:',
      'shadcn_flutter',
      'flutter_shadcn_ui',
    ]) {
      expect(
        pubspec.contains(forbidden),
        isFalse,
        reason: 'Forbidden dependency found in pubspec.yaml: $forbidden',
      );
    }
  });

  test('main AndroidManifest.xml does not request android.permission.INTERNET', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest.contains('android.permission.INTERNET'), isFalse);
  });

  test('Color(0x...) literals in lib/ only appear in neo_colors.dart', () {
    final dartFiles = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));

    for (final file in dartFiles) {
      final normalized = file.path.replaceAll('\\', '/');
      if (normalized.endsWith('core/design_system/tokens/neo_colors.dart')) continue;
      final content = file.readAsStringSync();
      expect(
        RegExp(r'Color\(\s*0x').hasMatch(content),
        isFalse,
        reason: 'Raw hex Color literal found outside neo_colors.dart in $normalized',
      );
    }
  });

  test('lib/ contains zero forbidden Material styled widgets and features/ has zero raw BoxShadow/Border.all',
      () {
    final dartFiles = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));

    for (final file in dartFiles) {
      final normalized = file.path.replaceAll('\\', '/');
      final content = file.readAsStringSync();

      for (final forbiddenWidget in <String>[
        'ElevatedButton(',
        'FilledButton(',
        'OutlinedButton(',
      ]) {
        expect(
          content.contains(forbiddenWidget),
          isFalse,
          reason: 'Forbidden Material styled widget $forbiddenWidget in $normalized',
        );
      }

      if (normalized.contains('/features/')) {
        expect(
          content.contains('Border.all('),
          isFalse,
          reason: 'Raw Border.all forbidden inside features/ ($normalized)',
        );
        expect(
          content.contains('BoxShadow('),
          isFalse,
          reason: 'Raw BoxShadow forbidden inside features/ ($normalized)',
        );
      }
    }
  });
}
