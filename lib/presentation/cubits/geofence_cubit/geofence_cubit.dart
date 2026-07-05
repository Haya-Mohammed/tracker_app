import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../../domain/entities/geofence_zone.dart';
import '../../../../domain/repositories/geofence_repository.dart';
import 'geofence_state.dart';

class GeofenceCubit extends Cubit<GeofenceState> {
  final GeofenceRepository _repository;
  StreamSubscription<GeofenceEvent>? _eventSub;

  GeofenceCubit({required GeofenceRepository repository})
    : _repository = repository,
      super(const GeofenceInitial());

  Future<void> loadZones() async {
    emit(const GeofenceLoading());
    try {
      final zones = await _repository.getZones();
      emit(GeofenceLoaded(zones: zones));
      _listenToEvents();
    } on RemoteFailure catch (e) {
      emit(GeofenceError(e.message));
    } on AuthFailure catch (e) {
      emit(GeofenceError(e.message));
    }
  }

  Future<void> addZone(GeofenceZone zone) async {
    try {
      final created = await _repository.addZone(zone);
      if (state is GeofenceLoaded) {
        final zones = List<GeofenceZone>.from((state as GeofenceLoaded).zones)..add(created);
        emit((state as GeofenceLoaded).copyWith(zones: zones));
      }
    } on RemoteFailure catch (e) {
      emit(GeofenceError(e.message));
    }
  }

  Future<void> updateZone(GeofenceZone zone) async {
    try {
      final updated = await _repository.updateZone(zone);
      if (state is GeofenceLoaded) {
        final zones = (state as GeofenceLoaded).zones
            .map((z) => z.id == updated.id ? updated : z)
            .toList();
        emit((state as GeofenceLoaded).copyWith(zones: zones));
      }
    } on RemoteFailure catch (e) {
      emit(GeofenceError(e.message));
    }
  }

  Future<void> deleteZone(String zoneId) async {
    try {
      await _repository.deleteZone(zoneId);
      if (state is GeofenceLoaded) {
        final zones = (state as GeofenceLoaded).zones.where((z) => z.id != zoneId).toList();
        emit((state as GeofenceLoaded).copyWith(zones: zones));
      }
    } on RemoteFailure catch (e) {
      emit(GeofenceError(e.message));
    }
  }

  void _listenToEvents() {
    _eventSub?.cancel();
    _eventSub = _repository.geofenceEventStream.listen((event) {
      if (state is GeofenceLoaded) {
        emit((state as GeofenceLoaded).copyWith(lastEvent: event));
      }
    });
  }

  @override
  Future<void> close() {
    _eventSub?.cancel();
    return super.close();
  }
}
