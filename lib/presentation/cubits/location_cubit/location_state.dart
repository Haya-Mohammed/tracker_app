import 'package:equatable/equatable.dart';
import 'package:tracker_app/domain/entities/location_point.dart';

abstract class LocationState extends Equatable {
  const LocationState();
  @override
  List<Object?> get props => [];
}

class LocationInitial extends LocationState {
  const LocationInitial();
}

class LocationLoading extends LocationState {
  const LocationLoading();
}

class LocationTracking extends LocationState {
  final LocationPoint current;
  final bool isActive;
  final double todayDistanceMeters;

  const LocationTracking({
    required this.current,
    this.isActive = true,
    this.todayDistanceMeters = 0,
  });

  LocationTracking copyWith({
    LocationPoint? current,
    bool? isActive,
    double? todayDistanceMeters,
  }) => LocationTracking(
    current: current ?? this.current,
    isActive: isActive ?? this.isActive,
    todayDistanceMeters: todayDistanceMeters ?? this.todayDistanceMeters,
  );

  @override
  List<Object?> get props => [current, isActive, todayDistanceMeters];
}

class LocationError extends LocationState {
  final String message;
  const LocationError(this.message);
  @override
  List<Object?> get props => [message];
}
