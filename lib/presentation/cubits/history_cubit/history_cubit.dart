import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/failures.dart';
import '../../../data/datasources/location_local_datasource.dart';
import '../../../domain/entities/location_point.dart';
import '../../../domain/repositories/location_repository.dart';
import 'history_state.dart';

class HistoryCubit extends Cubit<HistoryState> {
  final LocationRepository _repository;

  HistoryCubit({required LocationRepository repository})
    : _repository = repository,
      super(const HistoryInitial());

  Future<void> loadHistory(HistoryRange range) async {
    emit(const HistoryLoading());
    try {
      final (from, to) = _rangeToDateRange(range);
      final points = await _repository.getHistory(from: from, to: to);
      final dist = _totalDistance(points);
      final active = _activeTime(points);
      emit(
        HistoryLoaded(points: points, totalDistanceMeters: dist, activeTime: active, range: range),
      );
    } on RemoteFailure catch (e) {
      emit(HistoryError(e.message));
    } on CacheFailure catch (e) {
      emit(HistoryError(e.message));
    } on AuthFailure catch (e) {
      emit(HistoryError(e.message));
    }
  }

  // ── Private helpers ───────────────────────────────────────────────────────

  (DateTime, DateTime) _rangeToDateRange(HistoryRange range) {
    final now = DateTime.now();
    switch (range) {
      case HistoryRange.today:
        return (DateTime(now.year, now.month, now.day), now);
      case HistoryRange.yesterday:
        final y = now.subtract(const Duration(days: 1));
        return (DateTime(y.year, y.month, y.day), DateTime(y.year, y.month, y.day, 23, 59, 59));
      case HistoryRange.thisWeek:
        final weekStart = now.subtract(Duration(days: now.weekday - 1));
        return (DateTime(weekStart.year, weekStart.month, weekStart.day), now);
      case HistoryRange.custom:
        // Caller should pass explicit dates via loadCustomRange().
        return (DateTime(now.year, now.month, now.day), now);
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
    return total;
  }

  Duration _activeTime(List<LocationPoint> points) {
    if (points.length < 2) return Duration.zero;
    Duration total = Duration.zero;
    for (int i = 1; i < points.length; i++) {
      final gap = points[i].timestamp.difference(points[i - 1].timestamp);
      // Ignore gaps longer than 10 min (user was stationary / app was closed).
      if (gap < const Duration(minutes: 10)) total += gap;
    }
    return total;
  }
}
