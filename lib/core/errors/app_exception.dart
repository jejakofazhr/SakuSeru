sealed class AppException implements Exception {
  final String message;

  const AppException(this.message);

  @override
  String toString() => '$runtimeType: $message';
}

final class LedgerIntegrityException extends AppException {
  const LedgerIntegrityException(super.message);
}

final class BackupCorruptedException extends AppException {
  const BackupCorruptedException(super.message);
}

final class ReceiptUnreadableException extends AppException {
  const ReceiptUnreadableException(super.message);
}

final class DomainValidationException extends AppException {
  const DomainValidationException(super.message);
}
