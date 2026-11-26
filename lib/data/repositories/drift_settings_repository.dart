import '../../domain/contracts/i_settings_repository.dart';
import '../../domain/entities/app_settings_entity.dart';
import '../local/app_database.dart';
import 'drift_mappers.dart';

class DriftSettingsRepository implements ISettingsRepository {
  final AppDatabase _db;

  const DriftSettingsRepository(this._db);

  @override
  Future<AppSettingsEntity> getSettings() async {
    final row = await (_db.select(_db.appSettingsTable)
          ..where((t) => t.id.equals(1)))
        .getSingleOrNull();
    if (row == null) {
      return AppSettingsEntity.initial(DateTime.now().toUtc());
    }
    return DriftMappers.settingsFromRow(row);
  }

  @override
  Stream<AppSettingsEntity> watchSettings() {
    return (_db.select(_db.appSettingsTable)..where((t) => t.id.equals(1)))
        .watchSingleOrNull()
        .map(
          (row) => row == null
              ? AppSettingsEntity.initial(DateTime.now().toUtc())
              : DriftMappers.settingsFromRow(row),
        );
  }

  @override
  Future<void> saveSettings(AppSettingsEntity settings) async {
    await _db
        .into(_db.appSettingsTable)
        .insertOnConflictUpdate(DriftMappers.settingsToCompanion(settings));
  }
}
