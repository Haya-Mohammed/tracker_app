/// Thrown when a GPS / platform location call fails.
class LocationException implements Exception {
  final String message;
  const LocationException(this.message);
  @override
  String toString() => 'LocationException: $message';
}

/// Thrown when a Firestore read/write fails.
class RemoteDataException implements Exception {
  final String message;
  const RemoteDataException(this.message);
  @override
  String toString() => 'RemoteDataException: $message';
}

/// Thrown when SharedPreferences read/write fails.
class LocalCacheException implements Exception {
  final String message;
  const LocalCacheException(this.message);
  @override
  String toString() => 'LocalCacheException: $message';
}

/// Thrown when required OS permission is not granted.
class PermissionException implements Exception {
  final String message;
  const PermissionException(this.message);
  @override
  String toString() => 'PermissionException: $message';
}

/// Thrown when the user is not signed in.
class AuthException implements Exception {
  final String message;
  const AuthException(this.message);
  @override
  String toString() => 'AuthException: $message';
}
