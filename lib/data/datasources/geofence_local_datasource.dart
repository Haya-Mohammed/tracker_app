import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants.dart';
import '../../core/errors/exceptions.dart';
import '../../domain/repositories/geofence_repository.dart';
import '../models/geofence_model.dart';

abstract class GeofenceDataSource {
  Future<List<GeofenceModel>> getZones();
  Future<GeofenceModel> addZone(GeofenceModel zone);
  Future<GeofenceModel> updateZone(GeofenceModel zone);
  Future<void> deleteZone(String zoneId);
  Stream<GeofenceEvent> get geofenceEventStream;
}

class GeofenceDataSourceImpl implements GeofenceDataSource {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;
  final _uuid = const Uuid();

  // In production this stream is driven by the platform geofencing engine
  // (e.g., flutter_background_geolocation or geofence_flutter).
  // Here we expose a broadcast controller that the background service
  // can push events into.
  final StreamController<GeofenceEvent> _eventController =
      StreamController<GeofenceEvent>.broadcast();

  GeofenceDataSourceImpl({required this.firestore, required this.auth});

  CollectionReference<Map<String, dynamic>> get _zonesRef {
    final uid = auth.currentUser?.uid;
    if (uid == null) throw const AuthException('User not signed in.');
    return firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .collection(AppConstants.geofencesCollection);
  }

  @override
  Future<List<GeofenceModel>> getZones() async {
    try {
      final snap = await _zonesRef.get();
      return snap.docs.map(GeofenceModel.fromFirestore).toList();
    } on FirebaseException catch (e) {
      throw RemoteDataException(e.message ?? 'Failed to load geofences.');
    }
  }

  @override
  Future<GeofenceModel> addZone(GeofenceModel zone) async {
    try {
      final id = _uuid.v4();
      final data = zone.toFirestore();
      await _zonesRef.doc(id).set(data);
      // Return with the assigned id
      return GeofenceModel(
        id: id,
        name: zone.name,
        address: zone.address,
        latitude: zone.latitude,
        longitude: zone.longitude,
        radiusMeters: zone.radiusMeters,
        enabled: zone.enabled,
        alertOnEnter: zone.alertOnEnter,
        alertOnExit: zone.alertOnExit,
        createdAt: zone.createdAt,
      );
    } on FirebaseException catch (e) {
      throw RemoteDataException(e.message ?? 'Failed to add geofence.');
    }
  }

  @override
  Future<GeofenceModel> updateZone(GeofenceModel zone) async {
    try {
      await _zonesRef.doc(zone.id).update(zone.toFirestore());
      return zone;
    } on FirebaseException catch (e) {
      throw RemoteDataException(e.message ?? 'Failed to update geofence.');
    }
  }

  @override
  Future<void> deleteZone(String zoneId) async {
    try {
      await _zonesRef.doc(zoneId).delete();
    } on FirebaseException catch (e) {
      throw RemoteDataException(e.message ?? 'Failed to delete geofence.');
    }
  }

  @override
  Stream<GeofenceEvent> get geofenceEventStream => _eventController.stream;

  /// Call this from your background service / platform channel when the
  /// device crosses a zone boundary.
  void dispatchGeofenceEvent(GeofenceEvent event) => _eventController.add(event);

  void dispose() => _eventController.close();
}
