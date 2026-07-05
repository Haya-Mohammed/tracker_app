import 'package:tracker_app/data/datasources/geofence_local_datasource.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/geofence_zone.dart';
import '../../domain/repositories/geofence_repository.dart';
import '../models/geofence_model.dart';

class GeofenceRepositoryImpl implements GeofenceRepository {
  final GeofenceDataSource dataSource;

  GeofenceRepositoryImpl({required this.dataSource});

  @override
  Future<List<GeofenceZone>> getZones() async {
    try {
      return await dataSource.getZones();
    } on RemoteDataException catch (e) {
      throw RemoteFailure(e.message);
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    }
  }

  @override
  Future<GeofenceZone> addZone(GeofenceZone zone) async {
    try {
      final model = GeofenceModel.fromEntity(zone);
      return await dataSource.addZone(model);
    } on RemoteDataException catch (e) {
      throw RemoteFailure(e.message);
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    }
  }

  @override
  Future<GeofenceZone> updateZone(GeofenceZone zone) async {
    try {
      final model = GeofenceModel.fromEntity(zone);
      return await dataSource.updateZone(model);
    } on RemoteDataException catch (e) {
      throw RemoteFailure(e.message);
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    }
  }

  @override
  Future<void> deleteZone(String zoneId) async {
    try {
      await dataSource.deleteZone(zoneId);
    } on RemoteDataException catch (e) {
      throw RemoteFailure(e.message);
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    }
  }

  @override
  Stream<GeofenceEvent> get geofenceEventStream => dataSource.geofenceEventStream;
}
