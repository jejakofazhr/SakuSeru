import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakuseru/core/design_system/design_system.dart';
import 'package:sakuseru/core/errors/app_exception.dart';
import 'package:sakuseru/core/providers/app_toast_provider.dart';
import 'package:sakuseru/core/providers/domain_providers.dart';
import 'package:sakuseru/domain/contracts/i_envelope_repository.dart';
import 'package:sakuseru/domain/contracts/i_merchant_rule_repository.dart';
import 'package:sakuseru/domain/contracts/i_period_repository.dart';
import 'package:sakuseru/domain/contracts/i_settings_repository.dart';
import 'package:sakuseru/domain/contracts/i_transaction_repository.dart';
import 'package:sakuseru/domain/entities/transaction_draft.dart';
import 'package:sakuseru/domain/usecases/record_transaction_usecase.dart';
import 'package:sakuseru/features/shell/app_toast_host.dart';

class _StubUndoUseCase implements RecordTransactionUseCase {
  final List<String> undoneIds = <String>[];
  DomainValidationException? errorToThrow;
  Completer<void>? pendingUndo;

  @override
  Future<void> undoTransaction(String transactionId, {DateTime? nowUtc}) async {
    undoneIds.add(transactionId);
    if (pendingUndo != null) {
      await pendingUndo!.future;
    }
    if (errorToThrow != null) throw errorToThrow!;
  }

  @override
  Future<String> execute(ConfirmedTransactionInput input) =>
      throw UnimplementedError();

  @override
  Future<void> restoreTransaction(String transactionId, {DateTime? nowUtc}) =>
      throw UnimplementedError();

  @override
  IEnvelopeRepository get envelopeRepository => throw UnimplementedError();

  @override
  IMerchantRuleRepository get merchantRuleRepository => throw UnimplementedError();

  @override
  IPeriodRepository get periodRepository => throw UnimplementedError();

  @override
  ISettingsRepository get settingsRepository => throw UnimplementedError();

  @override
  ITransactionRepository get transactionRepository => throw UnimplementedError();
}

void main() {
  Widget buildShellWithToast(_StubUndoUseCase stubUndo) {
    return ProviderScope(
      overrides: [
        recordTransactionUseCaseProvider.overrideWithValue(stubUndo),
      ],
      child: MaterialApp(
        theme: NeoTheme.lightThemeData(),
        home: Scaffold(
          body: const AppToastHost(
            child: Center(child: Text('konten utama')),
          ),
          bottomNavigationBar: NeoBottomNav(
            currentIndex: 0,
            onSelect: (_) {},
            onScanTap: () {},
            onScanLongPress: () {},
          ),
        ),
      ),
    );
  }

  group('AppToastHost', () {
    testWidgets('shows undoable toast above bottom nav, resets 4s timer on replacement, and auto-dismisses',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final stubUndo = _StubUndoUseCase();
      await tester.pumpWidget(buildShellWithToast(stubUndo));

      final container = ProviderScope.containerOf(
        tester.element(find.text('konten utama')),
      );

      container.read(appToastProvider.notifier).showUndoable(
            message: 'Rp 28.000 dipotong dari Jajan',
            transactionId: 'tx-1',
          );
      await tester.pump();

      expect(find.text('Rp 28.000 dipotong dari Jajan'), findsOneWidget);
      expect(find.text('UNDO'), findsOneWidget);

      // FigCraft Review Focus #5: toast bottom sits above bottom nav top
      final toastBottom = tester.getBottomLeft(find.byType(NeoToast)).dy;
      final navTop = tester.getTopLeft(find.byType(NeoBottomNav)).dy;
      expect(toastBottom, lessThan(navTop));

      // Advance 3s, then replace with second toast -> fresh 4s timer
      await tester.pump(const Duration(seconds: 3));
      container.read(appToastProvider.notifier).showUndoable(
            message: 'Rp 30.000 dipotong dari Bensin',
            transactionId: 'tx-2',
          );
      await tester.pump();

      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Rp 30.000 dipotong dari Bensin'), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(NeoToast), findsNothing);
    });

    testWidgets('UNDO invokes undoTransaction and replaces failed undo with info toast without UNDO button',
        (tester) async {
      final stubUndo = _StubUndoUseCase();
      await tester.pumpWidget(buildShellWithToast(stubUndo));

      final container = ProviderScope.containerOf(
        tester.element(find.text('konten utama')),
      );

      container.read(appToastProvider.notifier).showUndoable(
            message: 'Rp 28.000 dipotong dari Jajan',
            transactionId: 'tx-1',
          );
      await tester.pump();

      await tester.tap(find.text('UNDO'));
      await tester.pump();

      expect(stubUndo.undoneIds, <String>['tx-1']);
      expect(find.byType(NeoToast), findsNothing);

      // Now simulate DomainValidationException during undo
      stubUndo.errorToThrow =
          const DomainValidationException('Periode anggaran sudah ditutup.');
      container.read(appToastProvider.notifier).showUndoable(
            message: 'Rp 15.000 dipotong dari Makan',
            transactionId: 'tx-closed',
          );
      await tester.pump();

      await tester.tap(find.text('UNDO'));
      await tester.pump();

      expect(find.text('Periode anggaran sudah ditutup.'), findsOneWidget);
      expect(find.text('UNDO'), findsNothing);

      // Drain 4s timer cleanly
      await tester.pump(const Duration(seconds: 4));
      expect(find.byType(NeoToast), findsNothing);
    });

    testWidgets('guards rapid double-tap on UNDO and unmounting mid-undo without StateError',
        (tester) async {
      final stubUndo = _StubUndoUseCase()..pendingUndo = Completer<void>();
      await tester.pumpWidget(buildShellWithToast(stubUndo));

      final container = ProviderScope.containerOf(
        tester.element(find.text('konten utama')),
      );

      container.read(appToastProvider.notifier).showUndoable(
            message: 'Rp 28.000 dipotong dari Jajan',
            transactionId: 'tx-race',
          );
      await tester.pump();

      // Two rapid taps while undoTransaction is awaiting pendingUndo
      await tester.tap(find.text('UNDO'));
      await tester.tap(find.text('UNDO'));
      expect(stubUndo.undoneIds, <String>['tx-race']);

      // Unmount widget tree before undo completes -> must not throw Riverpod disposed ref error
      await tester.pumpWidget(const SizedBox.shrink());
      stubUndo.pendingUndo!.complete();
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });
}
