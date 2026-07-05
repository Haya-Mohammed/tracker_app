import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tracker_app/domain/entities/location_point.dart';
import 'package:tracker_app/domain/repositories/location_repository.dart';

import '../../../core/errors/failures.dart';
import 'location_state.dart';

class LocationCubit extends Cubit<LocationState> {
  final LocationRepository _repository;
  StreamSubscription<LocationPoint>? _locationSub;

  LocationCubit({required LocationRepository repository})
    : _repository = repository,
      super(const LocationInitial());

  /// Begin listening to GPS and emit position updates.
  Future<void> startTracking() async {
    emit(const LocationLoading());
    try {
      final initial = await _repository.getCurrentLocation();
      final todayKm = await _repository.getTodayDistance();
      emit(LocationTracking(current: initial, todayDistanceMeters: todayKm));

      _locationSub = _repository.liveLocationStream.listen((point) async {
        await _repository.saveLocation(point);
        final dist = await _repository.getTodayDistance();
        if (state is LocationTracking) {
          emit((state as LocationTracking).copyWith(current: point, todayDistanceMeters: dist));
        }
      }, onError: (e) => emit(LocationError(e.toString())));
    } on LocationFailure catch (e) {
      emit(LocationError(e.message));
    } on PermissionFailure catch (e) {
      emit(LocationError(e.message));
    } on AuthFailure catch (e) {
      emit(LocationError(e.message));
    }
  }

  /// Pause / resume the live stream without killing state.
  void toggleTracking() {
    if (state is! LocationTracking) return;
    final current = state as LocationTracking;
    if (current.isActive) {
      _locationSub?.pause();
      emit(current.copyWith(isActive: false));
    } else {
      _locationSub?.resume();
      emit(current.copyWith(isActive: true));
    }
  }

  /// Fully stop tracking and release resources.
  Future<void> stopTracking() async {
    await _locationSub?.cancel();
    _locationSub = null;
    await _repository.stopTracking();
  }

  @override
  Future<void> close() async {
    await stopTracking();
    return super.close();
  }
}
