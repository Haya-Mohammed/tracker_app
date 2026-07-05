import 'package:equatable/equatable.dart';

import '../../../domain/entities/location_point.dart';

enum HistoryRange { today, yesterday, thisWeek, custom }

abstract class HistoryState extends Equatable {
  const HistoryState();
  @override
  List<Object?> get props => [];
}

class HistoryInitial extends HistoryState {
  const HistoryInitial();
}

class HistoryLoading extends HistoryState {
  const HistoryLoading();
}

class HistoryLoaded extends HistoryState {
  final List<LocationPoint> points;
  final double totalDistanceMeters;
  final Duration activeTime;
  final HistoryRange range;

  const HistoryLoaded({
    required this.points,
    required this.totalDistanceMeters,
    required this.activeTime,
    required this.range,
  });

  @override
  List<Object?> get props => [points, totalDistanceMeters, activeTime, range];
}

class HistoryError extends HistoryState {
  final String message;
  const HistoryError(this.message);
  @override
  List<Object?> get props => [message];
}
