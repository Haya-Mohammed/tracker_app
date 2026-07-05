import 'package:equatable/equatable.dart';

enum BatteryMode { highAccuracy, adaptive, batterySaver }

extension BatteryModeLabel on BatteryMode {
  String get label {
    switch (this) {
      case BatteryMode.highAccuracy:
        return 'High accuracy';
      case BatteryMode.adaptive:
        return 'Adaptive';
      case BatteryMode.batterySaver:
        return 'Battery saver';
    }
  }

  static BatteryMode fromLabel(String label) {
    switch (label) {
      case 'High accuracy':
        return BatteryMode.highAccuracy;
      case 'Battery saver':
        return BatteryMode.batterySaver;
      default:
        return BatteryMode.adaptive;
    }
  }
}

class AppSettings extends Equatable {
  final BatteryMode batteryMode;
  final bool backgroundTracking;
  final bool encryptStorage;
  final bool notifGeofence;
  final bool notifSharing;
  final bool notifSystem;

  const AppSettings({
    this.batteryMode = BatteryMode.adaptive,
    this.backgroundTracking = true,
    this.encryptStorage = true,
    this.notifGeofence = true,
    this.notifSharing = true,
    this.notifSystem = false,
  });

  AppSettings copyWith({
    BatteryMode? batteryMode,
    bool? backgroundTracking,
    bool? encryptStorage,
    bool? notifGeofence,
    bool? notifSharing,
    bool? notifSystem,
  }) => AppSettings(
    batteryMode: batteryMode ?? this.batteryMode,
    backgroundTracking: backgroundTracking ?? this.backgroundTracking,
    encryptStorage: encryptStorage ?? this.encryptStorage,
    notifGeofence: notifGeofence ?? this.notifGeofence,
    notifSharing: notifSharing ?? this.notifSharing,
    notifSystem: notifSystem ?? this.notifSystem,
  );

  @override
  List<Object?> get props => [
    batteryMode,
    backgroundTracking,
    encryptStorage,
    notifGeofence,
    notifSharing,
    notifSystem,
  ];
}
