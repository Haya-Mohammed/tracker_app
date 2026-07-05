import '../entities/location_point.dart';

abstract class LocationRepository {
  /// Stream of live GPS positions.
  Stream<LocationPoint> get liveLocationStream;

  /// Fetch the latest single position.
  Future<LocationPoint> getCurrentLocation();

  /// Persist a location point (local cache + remote sync).
  Future<void> saveLocation(LocationPoint point);

  /// Load history for a given UTC date range.
  Future<List<LocationPoint>> getHistory({required DateTime from, required DateTime to});

  /// Total distance (metres) walked today.
  Future<double> getTodayDistance();

  /// Stop the live stream and background service.
  Future<void> stopTracking();
}
