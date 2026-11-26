import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppToastState {
  final int id;
  final String message;
  final String? undoTransactionId;

  const AppToastState({
    required this.id,
    required this.message,
    this.undoTransactionId,
  });
}

class AppToastController extends Notifier<AppToastState?> {
  int _nextId = 0;

  @override
  AppToastState? build() => null;

  void showUndoable({
    required String message,
    required String transactionId,
  }) {
    state = AppToastState(
      id: ++_nextId,
      message: message,
      undoTransactionId: transactionId,
    );
  }

  void showInfo(String message) {
    state = AppToastState(
      id: ++_nextId,
      message: message,
    );
  }

  void dismiss() {
    state = null;
  }
}

final appToastProvider = NotifierProvider<AppToastController, AppToastState?>(
  AppToastController.new,
);
