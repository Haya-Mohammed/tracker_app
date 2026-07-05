import 'package:equatable/equatable.dart';

class GeofenceZone extends Equatable {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final double radiusMeters;
  final bool enabled;
  final bool alertOnEnter;
  final bool alertOnExit;
  final DateTime createdAt;

  const GeofenceZone({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
    this.enabled = true,
    this.alertOnEnter = true,
    this.alertOnExit = true,
    required this.createdAt,
  });

  GeofenceZone copyWith({
    String? name,
    String? address,
    double? latitude,
    double? longitude,
    double? radiusMeters,
    bool? enabled,
    bool? alertOnEnter,
    bool? alertOnExit,
  }) => GeofenceZone(
    id: id,
    name: name ?? this.name,
    address: address ?? this.address,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    radiusMeters: radiusMeters ?? this.radiusMeters,
    enabled: enabled ?? this.enabled,
    alertOnEnter: alertOnEnter ?? this.alertOnEnter,
    alertOnExit: alertOnExit ?? this.alertOnExit,
    createdAt: createdAt,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    address,
    latitude,
    longitude,
    radiusMeters,
    enabled,
    alertOnEnter,
    alertOnExit,
  ];
}
