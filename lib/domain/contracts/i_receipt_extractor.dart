import '../entities/receipt_extraction.dart';

abstract interface class IReceiptExtractor {
  Future<RawReceiptExtraction> extractFromImage({
    required String imagePath,
    required bool isScreenshotQris,
  });
}

abstract interface class IImagePreprocessor {
  Future<String> preprocessForOcr(String sourcePath);

  Future<void> cleanupTempFile(String processedPath);
}
