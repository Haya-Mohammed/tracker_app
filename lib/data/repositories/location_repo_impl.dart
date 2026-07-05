import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/location_point.dart';
import '../../domain/repositories/location_repository.dart';
import '../datasources/location_local_datasource.dart';
import '../datasources/location_remote_datasource.dart';
import '../models/location_model.dart';

class LocationRepositoryImpl implements LocationRepository {
  final LocationLocalDataSource local;
  final LocationRemoteDataSource remote;

  LocationRepositoryImpl({required this.local, required this.remote});

  @override
  Stream<LocationPoint> get liveLocationStream {
    return local.liveStream.asyncMap((model) async {
      // Fire-and-forget upload; don't block the stream on network latency.
      _uploadQuietly(model);
      return model as LocationPoint;
    });
  }

  @override
  Future<LocationPoint> getCurrentLocation() async {
    try {
      return await local.getLastKnownLocation();
    } on PermissionException catch (e) {
      throw PermissionFailure(e.message);
    } on LocationException catch (e) {
      throw LocationFailure(e.message);
    }
  }

  @override
  Future<void> saveLocation(LocationPoint point) async {
    try {
      final model = LocationModel.fromEntity(point);
      // Cache locally first (offline-resilient).
      final cached = await local.getCachedLocations();
      cached.add(model);
      // Keep only the last 500 points on device.
      final trimmed = cached.length > 500 ? cached.sublist(cached.length - 500) : cached;
      await local.cacheLocations(trimmed);
      // Then push to Firestore.
      await remote.uploadLocation(model);
    } on LocalCacheException catch (e) {
      throw CacheFailure(e.message);
    } on RemoteDataException catch (e) {
      throw RemoteFailure(e.message);
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    }
  }

  @override
  Future<List<LocationPoint>> getHistory({required DateTime from, required DateTime to}) async {
    try {
      // Try remote first; fall back to local cache on failure.
      final points = await remote.fetchHistory(from: from, to: to);
      return points;
    } on RemoteDataException {
      // Network unavailable — serve from cache.
      final cached = await local.getCachedLocations();
      return cached.where((p) => p.timestamp.isAfter(from) && p.timestamp.isBefore(to)).toList();
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    }
  }

  @override
  Future<double> getTodayDistance() async {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);
    final points = await getHistory(from: midnight, to: now);
    return _totalDistance(points);
  }

  @override
  Future<void> stopTracking() async {
    await local.stopTracking();
  }

  // ── Private helpers ───────────────────────────────────────────────────────

  Future<void> _uploadQuietly(LocationModel model) async {
    try {
      await remote.uploadLocation(model);
    } catch (_) {
      // Silently buffer; a background sync job would retry later.
    }
  }

  double _totalDistance(List<LocationPoint> points) {
    if (points.length < 2) return 0;
    double total = 0;
    for (int i = 1; i < points.length; i++) {
      total += LocationLocalDataSourceImpl.distanceBetween(
        points[i - 1].latitude,
        points[i - 1].longitude,
        points[i].latitude,
        points[i].longitude,
      );
    }
    return total; // metres
  }
}
