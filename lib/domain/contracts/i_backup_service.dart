import '../entities/receipt_extraction.dart';

abstract interface class IBackupService {
  Future<String> exportBackupFile();

  Future<RestoreSummary> importBackupFile(String filePath);

  Future<String> exportPeriodToCsv(String periodId);
}
