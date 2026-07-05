import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants.dart';
import '../../core/errors/exceptions.dart';
import '../models/location_model.dart';

abstract class LocationLocalDataSource {
  Stream<LocationModel> get liveStream;
  Future<LocationModel> getLastKnownLocation();
  Future<void> cacheLocations(List<LocationModel> locations);
  Future<List<LocationModel>> getCachedLocations();
  Future<void> stopTracking();
}

class LocationLocalDataSourceImpl implements LocationLocalDataSource {
  final SharedPreferences prefs;
  final _uuid = const Uuid();

  StreamController<LocationModel>? _controller;
  StreamSubscription<Position>? _positionSub;

  LocationLocalDataSourceImpl({required this.prefs});

  @override
  Stream<LocationModel> get liveStream {
    _controller ??= StreamController<LocationModel>.broadcast(
      onListen: _startGeolocator,
      onCancel: _stopGeolocator,
    );
    return _controller!.stream;
  }

  void _startGeolocator() async {
    try {
      final permission = await _checkPermission();
      if (!permission) {
        _controller?.addError(const PermissionException('Location permission denied'));
        return;
      }

      const settings = LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // emit only when moved ≥ 10 m
      );

      _positionSub = Geolocator.getPositionStream(locationSettings: settings).listen(
        (pos) {
          _controller?.add(_positionToModel(pos));
        },
        onError: (e) {
          _controller?.addError(LocationException(e.toString()));
        },
      );
    } catch (e) {
      _controller?.addError(LocationException(e.toString()));
    }
  }

  void _stopGeolocator() {
    _positionSub?.cancel();
    _positionSub = null;
  }

  @override
  Future<LocationModel> getLastKnownLocation() async {
    await _checkPermission();
    try {
      final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      return _positionToModel(pos);
    } catch (e) {
      throw LocationException(e.toString());
    }
  }

  @override
  Future<void> stopTracking() async {
    await _positionSub?.cancel();
    _positionSub = null;
    await _controller?.close();
    _controller = null;
  }

  @override
  Future<void> cacheLocations(List<LocationModel> locations) async {
    try {
      final encoded = jsonEncode(locations.map((l) => l.toJson()).toList());
      await prefs.setString(AppConstants.keyCachedLocations, encoded);
    } catch (e) {
      throw LocalCacheException(e.toString());
    }
  }

  @override
  Future<List<LocationModel>> getCachedLocations() async {
    try {
      final raw = prefs.getString(AppConstants.keyCachedLocations);
      if (raw == null) return [];
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => LocationModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      throw LocalCacheException(e.toString());
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  LocationModel _positionToModel(Position pos) => LocationModel(
    id: _uuid.v4(),
    latitude: pos.latitude,
    longitude: pos.longitude,
    altitude: pos.altitude,
    accuracy: pos.accuracy,
    speed: pos.speed,
    timestamp: pos.timestamp,
  );

  Future<bool> _checkPermission() async {
    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
      throw const PermissionException('Location permission is required for tracking.');
    }
    return true;
  }

  /// Haversine distance between two lat/lng pairs in metres.
  static double distanceBetween(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371000.0;
    final phi1 = lat1 * pi / 180;
    final phi2 = lat2 * pi / 180;
    final dPhi = (lat2 - lat1) * pi / 180;
    final dLambda = (lon2 - lon1) * pi / 180;
    final a =
        sin(dPhi / 2) * sin(dPhi / 2) + cos(phi1) * cos(phi2) * sin(dLambda / 2) * sin(dLambda / 2);
    return r * 2 * atan2(sqrt(a), sqrt(1 - a));
  }
}
