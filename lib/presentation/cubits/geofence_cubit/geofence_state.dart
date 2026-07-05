import 'package:equatable/equatable.dart';
import 'package:tracker_app/domain/entities/geofence_zone.dart';
import 'package:tracker_app/domain/repositories/geofence_repository.dart';

abstract class GeofenceState extends Equatable {
  const GeofenceState();
  @override
  List<Object?> get props => [];
}

class GeofenceInitial extends GeofenceState {
  const GeofenceInitial();
}

class GeofenceLoading extends GeofenceState {
  const GeofenceLoading();
}

class GeofenceLoaded extends GeofenceState {
  final List<GeofenceZone> zones;
  final GeofenceEvent? lastEvent;

  const GeofenceLoaded({required this.zones, this.lastEvent});

  GeofenceLoaded copyWith({List<GeofenceZone>? zones, GeofenceEvent? lastEvent}) =>
      GeofenceLoaded(zones: zones ?? this.zones, lastEvent: lastEvent ?? this.lastEvent);

  @override
  List<Object?> get props => [zones, lastEvent];
}

class GeofenceError extends GeofenceState {
  final String message;
  const GeofenceError(this.message);
  @override
  List<Object?> get props => [message];
}
