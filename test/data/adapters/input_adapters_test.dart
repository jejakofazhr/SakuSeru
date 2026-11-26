import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/core/errors/app_exception.dart';
import 'package:sakuseru/data/adapters/manual_form_adapter.dart';
import 'package:sakuseru/data/adapters/quick_text_adapter.dart';
import 'package:sakuseru/data/local/app_database.dart';
import 'package:sakuseru/data/repositories/drift_merchant_rule_repository.dart';
import 'package:sakuseru/domain/entities/envelope_entity.dart';
import 'package:sakuseru/domain/entities/transaction_draft.dart';
import 'package:sakuseru/domain/entities/transaction_entity.dart';
import 'package:sakuseru/domain/services/category_resolver.dart';

void main() {
  late AppDatabase db;
  late CategoryResolver resolver;
  late QuickTextAdapter quickAdapter;
  late ManualFormAdapter manualAdapter;
  late List<EnvelopeSummary> envelopes;

  final now = DateTime.utc(2026, 11, 26);

  EnvelopeSummary makeEnv(String id, String name) {
    return EnvelopeSummary(
      envelope: EnvelopeEntity(
        id: id,
        periodId: 'p1',
        name: name,
        envelopeType: EnvelopeType.expense,
        iconKey: 'ic_makan',
        colorToken: 'financeFood',
        allocatedAmount: 500000,
        rolloverInAmount: 0,
        includeInSafeToSpend: true,
        sortOrder: 0,
        createdAt: now,
        updatedAt: now,
      ),
      totalSpent: 0,
    );
  }

  setUp(() {
    db = AppDatabase.inMemory();
    final dict = MerchantDictionary.fromJsonString(
      File('assets/data/id_merchant_dict.json').readAsStringSync(),
    );
    resolver = CategoryResolver(
      ruleRepository: DriftMerchantRuleRepository(db),
      dictionary: dict,
    );
    quickAdapter = QuickTextAdapter(categoryResolver: resolver);
    manualAdapter = ManualFormAdapter(categoryResolver: resolver);
    envelopes = <EnvelopeSummary>[
      makeEnv('env-makan', 'Makan'),
      makeEnv('env-jajan', 'Jajan'),
      makeEnv('env-bensin', 'Bensin'),
    ];
  });

  tearDown(() async {
    await db.close();
  });

  group('QuickTextAdapter & ManualFormAdapter', () {
    test('QuickTextAdapter parses natural string and resolves envelope via CategoryResolver',
        () async {
      final draft = await quickAdapter.parse('kopi kenangan 28rb', envelopes);
      expect(draft.totalAmount, 28000);
      expect(draft.merchantName, 'kopi kenangan');
      expect(draft.source, InputSource.quickText);
      expect(draft.items.single.envelopeId, 'env-jajan');
      expect(draft.confidence, 0.85);
    });

    test('QuickTextAdapter throws DomainValidationException on invalid input or empty envelopes',
        () async {
      expect(
        () => quickAdapter.parse('tanpa angka', envelopes),
        throwsA(isA<DomainValidationException>()),
      );
      expect(
        () => quickAdapter.parse('kopi 25rb', const <EnvelopeSummary>[]),
        throwsA(isA<DomainValidationException>()),
      );
    });

    test('ManualFormAdapter handles explicit envelope, auto-resolved merchant, and split validation',
        () async {
      final explicit = await manualAdapter.parse(
        const ManualEntryPayload(
          amount: 45000,
          merchantName: 'Warteg',
          selectedEnvelopeId: 'env-makan',
          paymentMethod: 'Cash',
        ),
        envelopes,
      );
      expect(explicit.totalAmount, 45000);
      expect(explicit.source, InputSource.manual);
      expect(explicit.confidence, 1.0);
      expect(explicit.items.single.envelopeId, 'env-makan');

      final autoResolved = await manualAdapter.parse(
        const ManualEntryPayload(amount: 30000, merchantName: 'Pertalite'),
        envelopes,
      );
      expect(autoResolved.items.single.envelopeId, 'env-bensin');
      expect(autoResolved.confidence, 0.85);

      expect(
        () => manualAdapter.parse(
          const ManualEntryPayload(
            amount: 50000,
            splits: <DraftSplitItem>[
              DraftSplitItem(
                envelopeId: 'env-makan',
                amount: 30000,
                confidence: 1.0,
                matchTier: CategoryMatchTier.userMemory,
              ),
            ],
          ),
          envelopes,
        ),
        throwsA(isA<DomainValidationException>()),
      );

      // Explicit splits referencing unknown envelopeId must throw DomainValidationException
      expect(
        () => manualAdapter.parse(
          const ManualEntryPayload(
            amount: 30000,
            splits: <DraftSplitItem>[
              DraftSplitItem(
                envelopeId: 'env-tidak-ada',
                amount: 30000,
                confidence: 1.0,
                matchTier: CategoryMatchTier.userMemory,
              ),
            ],
          ),
          envelopes,
        ),
        throwsA(isA<DomainValidationException>()),
      );
    });
  });
}
