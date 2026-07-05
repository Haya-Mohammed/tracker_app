import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/geofence_zone.dart';

class GeofenceModel extends GeofenceZone {
  const GeofenceModel({
    required super.id,
    required super.name,
    required super.address,
    required super.latitude,
    required super.longitude,
    required super.radiusMeters,
    super.enabled,
    super.alertOnEnter,
    super.alertOnExit,
    required super.createdAt,
  });

  factory GeofenceModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return GeofenceModel(
      id: doc.id,
      name: d['name'] as String,
      address: d['address'] as String? ?? '',
      latitude: (d['latitude'] as num).toDouble(),
      longitude: (d['longitude'] as num).toDouble(),
      radiusMeters: (d['radiusMeters'] as num).toDouble(),
      enabled: d['enabled'] as bool? ?? true,
      alertOnEnter: d['alertOnEnter'] as bool? ?? true,
      alertOnExit: d['alertOnExit'] as bool? ?? true,
      createdAt: (d['createdAt'] as Timestamp).toDate(),
    );
  }

  factory GeofenceModel.fromEntity(GeofenceZone e) => GeofenceModel(
    id: e.id,
    name: e.name,
    address: e.address,
    latitude: e.latitude,
    longitude: e.longitude,
    radiusMeters: e.radiusMeters,
    enabled: e.enabled,
    alertOnEnter: e.alertOnEnter,
    alertOnExit: e.alertOnExit,
    createdAt: e.createdAt,
  );

  Map<String, dynamic> toFirestore() => {
    'name': name,
    'address': address,
    'latitude': latitude,
    'longitude': longitude,
    'radiusMeters': radiusMeters,
    'enabled': enabled,
    'alertOnEnter': alertOnEnter,
    'alertOnExit': alertOnExit,
    'createdAt': Timestamp.fromDate(createdAt),
  };
}
