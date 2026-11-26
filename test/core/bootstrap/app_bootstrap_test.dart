import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sakuseru/core/bootstrap/app_bootstrap.dart';
import 'package:sakuseru/data/local/app_database.dart';
import 'package:sakuseru/data/repositories/drift_envelope_repository.dart';
import 'package:sakuseru/data/repositories/drift_period_repository.dart';
import 'package:sakuseru/data/repositories/drift_settings_repository.dart';
import 'package:sakuseru/domain/entities/envelope_entity.dart';
import 'package:sakuseru/domain/usecases/allocate_payday_usecase.dart';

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

  test('file-backed AppDatabase persists payday period and envelopes across close and reopen',
      () async {
    final tempDir = await Directory.systemTemp.createTemp('sakuseru_m3_test_');
    addTearDown(() async {
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    final dbFile = File(p.join(tempDir.path, 'sakuseru.sqlite'));

    final db1 = AppDatabase(NativeDatabase(dbFile));
    final allocate = AllocatePaydayUseCase(
      periodRepository: DriftPeriodRepository(db1),
      settingsRepository: DriftSettingsRepository(db1),
    );
    final created = await allocate.execute(
      AllocatePaydayInput(
        displayName: 'Rina',
        totalIncome: 4000000,
        paydayDay: 25,
        referenceDate: DateTime(2026, 11, 26),
        periodLabel: 'Desember 2026',
        envelopes: const <EnvelopeAllocationDraft>[
          EnvelopeAllocationDraft(
            name: 'Makan',
            type: EnvelopeType.expense,
            iconKey: 'ic_makan',
            colorToken: 'financeFood',
            allocatedAmount: 4000000,
            includeInSafeToSpend: true,
          ),
        ],
      ),
    );
    await db1.close();

    final db2 = AppDatabase(NativeDatabase(dbFile));
    addTearDown(db2.close);

    final reloadedPeriod = await DriftPeriodRepository(db2).getActivePeriod();
    final reloadedEnvs =
        await DriftEnvelopeRepository(db2).getSummariesByPeriod(created.id);
    final reloadedSettings = await DriftSettingsRepository(db2).getSettings();

    expect(reloadedPeriod?.id, created.id);
    expect(reloadedEnvs.single.remaining, 4000000);
    expect(reloadedSettings.displayName, 'Rina');
  });
}
