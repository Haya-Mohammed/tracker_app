import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/location_point.dart';

class LocationModel extends LocationPoint {
  const LocationModel({
    required super.id,
    required super.latitude,
    required super.longitude,
    super.altitude,
    super.accuracy,
    super.speed,
    required super.timestamp,
    super.address,
  });

  factory LocationModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return LocationModel(
      id: doc.id,
      latitude: (d['latitude'] as num).toDouble(),
      longitude: (d['longitude'] as num).toDouble(),
      altitude: (d['altitude'] as num?)?.toDouble(),
      accuracy: (d['accuracy'] as num?)?.toDouble(),
      speed: (d['speed'] as num?)?.toDouble(),
      timestamp: (d['timestamp'] as Timestamp).toDate(),
      address: d['address'] as String?,
    );
  }

  factory LocationModel.fromJson(Map<String, dynamic> json) => LocationModel(
    id: json['id'] as String,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    altitude: (json['altitude'] as num?)?.toDouble(),
    accuracy: (json['accuracy'] as num?)?.toDouble(),
    speed: (json['speed'] as num?)?.toDouble(),
    timestamp: DateTime.parse(json['timestamp'] as String),
    address: json['address'] as String?,
  );

  factory LocationModel.fromEntity(LocationPoint e) => LocationModel(
    id: e.id,
    latitude: e.latitude,
    longitude: e.longitude,
    altitude: e.altitude,
    accuracy: e.accuracy,
    speed: e.speed,
    timestamp: e.timestamp,
    address: e.address,
  );

  Map<String, dynamic> toFirestore() => {
    'latitude': latitude,
    'longitude': longitude,
    if (altitude != null) 'altitude': altitude,
    if (accuracy != null) 'accuracy': accuracy,
    if (speed != null) 'speed': speed,
    'timestamp': Timestamp.fromDate(timestamp),
    if (address != null) 'address': address,
  };

  Map<String, dynamic> toJson() => {
    'id': id,
    'latitude': latitude,
    'longitude': longitude,
    if (altitude != null) 'altitude': altitude,
    if (accuracy != null) 'accuracy': accuracy,
    if (speed != null) 'speed': speed,
    'timestamp': timestamp.toIso8601String(),
    if (address != null) 'address': address,
  };
}
