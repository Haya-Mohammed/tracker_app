import '../entities/geofence_zone.dart';

abstract class GeofenceRepository {
  /// All saved zones for the current user.
  Future<List<GeofenceZone>> getZones();

  /// Persist a new zone locally and remotely.
  Future<GeofenceZone> addZone(GeofenceZone zone);

  /// Update an existing zone.
  Future<GeofenceZone> updateZone(GeofenceZone zone);

  /// Delete a zone by id.
  Future<void> deleteZone(String zoneId);

  /// Stream of zone events (enter / exit) from the platform geofencing engine.
  Stream<GeofenceEvent> get geofenceEventStream;
}

class GeofenceEvent {
  final String zoneId;
  final GeofenceEventType type;
  final DateTime timestamp;

  const GeofenceEvent({required this.zoneId, required this.type, required this.timestamp});
}

enum GeofenceEventType { entered, exited }
