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

  test('Color(0x...) and Colors.* literals in lib/ only appear in neo_colors.dart', () {
    final dartFiles = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'));

    for (final file in dartFiles) {
      final normalized = file.path.replaceAll('\\', '/');
      if (normalized.endsWith('core/design_system/tokens/neo_colors.dart')) continue;
      final content = file.readAsStringSync();
      expect(
        RegExp(r'Color\(\s*0x').hasMatch(content),
        isFalse,
        reason: 'Raw hex Color literal found outside neo_colors.dart in $normalized',
      );
      expect(
        RegExp(r'\bColors\.').hasMatch(content),
        isFalse,
        reason: 'Material Colors.* reference found outside neo_colors.dart in $normalized',
      );
    }
  });

  test('lib/ contains zero forbidden Material styled widgets and features/ has zero raw BoxShadow/Border.all/DAO',
      () {
    final dartFiles = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'));

    for (final file in dartFiles) {
      final normalized = file.path.replaceAll('\\', '/');
      final content = file.readAsStringSync();
      final codeWithoutComments =
          content.replaceAll(RegExp(r'//.*$', multiLine: true), '');

      for (final forbiddenWidget in <String>[
        'ElevatedButton(',
        'FilledButton(',
        'OutlinedButton(',
        'FloatingActionButton(',
      ]) {
        expect(
          codeWithoutComments.contains(forbiddenWidget),
          isFalse,
          reason: 'Forbidden Material styled widget $forbiddenWidget in $normalized',
        );
      }

      for (final forbiddenPattern in <RegExp>[
        RegExp(r'\bCard\s*\('),
        RegExp(r'\bChip\s*\('),
        RegExp(r'\bChoiceChip\s*\('),
        RegExp(r'\bFilterChip\s*\('),
      ]) {
        expect(
          forbiddenPattern.hasMatch(codeWithoutComments),
          isFalse,
          reason: 'Forbidden Material Card/Chip widget (${forbiddenPattern.pattern}) in $normalized',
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
        expect(
          content.contains('data/local/') || content.contains('Drift'),
          isFalse,
          reason: 'Direct Drift/DAO access forbidden inside features/ ($normalized)',
        );
      }
    }
  });

  test('lib/domain/ remains 100% pure Dart without Drift or Material UI imports', () {
    final domainDir = Directory('lib/domain');
    expect(domainDir.existsSync(), isTrue);

    final domainFiles = domainDir
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));

    for (final file in domainFiles) {
      final normalized = file.path.replaceAll('\\', '/');
      final content = file.readAsStringSync();
      for (final forbiddenImport in <String>[
        'package:drift/',
        'package:flutter/material.dart',
        'package:material_ui/',
      ]) {
        expect(
          content.contains(forbiddenImport),
          isFalse,
          reason: 'Forbidden framework/DB import $forbiddenImport in pure domain file $normalized',
        );
      }
    }
  });
}
