import '../entities/app_settings_entity.dart';

abstract interface class ISettingsRepository {
  Future<AppSettingsEntity> getSettings();

  Stream<AppSettingsEntity> watchSettings();

  Future<void> saveSettings(AppSettingsEntity settings);
}
