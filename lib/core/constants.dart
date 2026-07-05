class AppConstants {
  // Firestore collection paths
  static const String usersCollection = 'users';
  static const String locationsCollection = 'locations';
  static const String geofencesCollection = 'geofences';
  static const String circleCollection = 'circle';

  // SharedPreferences keys
  static const String keyBatteryMode = 'battery_mode';
  static const String keyBackgroundTracking = 'background_tracking';
  static const String keyEncryptStorage = 'encrypt_storage';
  static const String keyNotifGeofence = 'notif_geofence';
  static const String keyNotifSharing = 'notif_sharing';
  static const String keyNotifSystem = 'notif_system';
  static const String keyCachedLocations = 'cached_locations';
  static const String keyLiveShare = 'live_share_enabled';

  // Location update intervals (milliseconds)
  static const int highAccuracyInterval = 5000; // 5 s
  static const int adaptiveInterval = 15000; // 15 s
  static const int batterySaverInterval = 60000; // 60 s

  // Geofence
  static const double defaultZoneRadiusMeters = 150.0;

  // Tracking link expiry
  static const Duration trackingLinkExpiry = Duration(hours: 24);
}
