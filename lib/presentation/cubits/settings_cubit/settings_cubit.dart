import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/failures.dart';
import '../../../domain/entities/app_settings.dart';
import '../../../domain/repositories/settings_repository.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  final SettingsRepository _repository;

  SettingsCubit({required SettingsRepository repository})
    : _repository = repository,
      super(const SettingsInitial());

  Future<void> loadSettings() async {
    emit(const SettingsLoading());
    try {
      final settings = await _repository.getSettings();
      emit(SettingsLoaded(settings));
    } on CacheFailure catch (e) {
      emit(SettingsError(e.message));
    }
  }

  Future<void> updateSettings(AppSettings settings) async {
    try {
      await _repository.saveSettings(settings);
      emit(SettingsLoaded(settings));
    } on CacheFailure catch (e) {
      emit(SettingsError(e.message));
    }
  }

  /// Convenience helpers so screens don't have to build the full copyWith.

  Future<void> setBatteryMode(BatteryMode mode) async {
    if (state is! SettingsLoaded) return;
    final s = (state as SettingsLoaded).settings;
    await updateSettings(s.copyWith(batteryMode: mode));
  }

  Future<void> setBackgroundTracking(bool v) async {
    if (state is! SettingsLoaded) return;
    await updateSettings((state as SettingsLoaded).settings.copyWith(backgroundTracking: v));
  }

  Future<void> setEncryptStorage(bool v) async {
    if (state is! SettingsLoaded) return;
    await updateSettings((state as SettingsLoaded).settings.copyWith(encryptStorage: v));
  }

  Future<void> setNotifGeofence(bool v) async {
    if (state is! SettingsLoaded) return;
    await updateSettings((state as SettingsLoaded).settings.copyWith(notifGeofence: v));
  }

  Future<void> setNotifSharing(bool v) async {
    if (state is! SettingsLoaded) return;
    await updateSettings((state as SettingsLoaded).settings.copyWith(notifSharing: v));
  }

  Future<void> setNotifSystem(bool v) async {
    if (state is! SettingsLoaded) return;
    await updateSettings((state as SettingsLoaded).settings.copyWith(notifSystem: v));
  }
}
