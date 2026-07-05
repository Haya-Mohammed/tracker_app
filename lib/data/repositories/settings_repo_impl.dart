import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_datasource.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsDataSource dataSource;
  const SettingsRepositoryImpl({required this.dataSource});

  @override
  Future<AppSettings> getSettings() async {
    try {
      return await dataSource.getSettings();
    } on LocalCacheException catch (e) {
      throw CacheFailure(e.message);
    }
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    try {
      await dataSource.saveSettings(settings);
    } on LocalCacheException catch (e) {
      throw CacheFailure(e.message);
    }
  }
}
