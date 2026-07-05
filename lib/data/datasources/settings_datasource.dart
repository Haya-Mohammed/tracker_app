import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants.dart';
import '../../core/errors/exceptions.dart';
import '../../domain/entities/app_settings.dart';

abstract class SettingsDataSource {
  Future<AppSettings> getSettings();
  Future<void> saveSettings(AppSettings settings);
}

class SettingsDataSourceImpl implements SettingsDataSource {
  final SharedPreferences prefs;
  const SettingsDataSourceImpl({required this.prefs});

  @override
  Future<AppSettings> getSettings() async {
    try {
      final modeLabel = prefs.getString(AppConstants.keyBatteryMode) ?? BatteryMode.adaptive.label;
      return AppSettings(
        batteryMode: BatteryModeLabel.fromLabel(modeLabel),
        backgroundTracking: prefs.getBool(AppConstants.keyBackgroundTracking) ?? true,
        encryptStorage: prefs.getBool(AppConstants.keyEncryptStorage) ?? true,
        notifGeofence: prefs.getBool(AppConstants.keyNotifGeofence) ?? true,
        notifSharing: prefs.getBool(AppConstants.keyNotifSharing) ?? true,
        notifSystem: prefs.getBool(AppConstants.keyNotifSystem) ?? false,
      );
    } catch (e) {
      throw LocalCacheException(e.toString());
    }
  }

  @override
  Future<void> saveSettings(AppSettings s) async {
    try {
      await Future.wait([
        prefs.setString(AppConstants.keyBatteryMode, s.batteryMode.label),
        prefs.setBool(AppConstants.keyBackgroundTracking, s.backgroundTracking),
        prefs.setBool(AppConstants.keyEncryptStorage, s.encryptStorage),
        prefs.setBool(AppConstants.keyNotifGeofence, s.notifGeofence),
        prefs.setBool(AppConstants.keyNotifSharing, s.notifSharing),
        prefs.setBool(AppConstants.keyNotifSystem, s.notifSystem),
      ]);
    } catch (e) {
      throw LocalCacheException(e.toString());
    }
  }
}
