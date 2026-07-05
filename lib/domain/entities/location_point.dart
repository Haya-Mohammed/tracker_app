import 'package:equatable/equatable.dart';

class LocationPoint extends Equatable {
  final String id;
  final double latitude;
  final double longitude;
  final double? altitude;
  final double? accuracy; // metres
  final double? speed; // m/s
  final DateTime timestamp;
  final String? address;

  const LocationPoint({
    required this.id,
    required this.latitude,
    required this.longitude,
    this.altitude,
    this.accuracy,
    this.speed,
    required this.timestamp,
    this.address,
  });

  @override
  List<Object?> get props => [
    id,
    latitude,
    longitude,
    altitude,
    accuracy,
    speed,
    timestamp,
    address,
  ];
}
