import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants.dart';
import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/member.dart';
import '../../domain/repositories/sharing_repository.dart';
import '../datasources/sharing_datasource.dart';

class SharingRepositoryImpl implements SharingRepository {
  final SharingDataSource dataSource;
  final SharedPreferences prefs;

  SharingRepositoryImpl({required this.dataSource, required this.prefs});

  @override
  Future<bool> getLiveShareEnabled() async {
    return prefs.getBool(AppConstants.keyLiveShare) ?? true;
  }

  @override
  Future<void> setLiveShareEnabled(bool enabled) async {
    await prefs.setBool(AppConstants.keyLiveShare, enabled);
  }

  @override
  Stream<List<Member>> get circleStream {
    try {
      return dataSource.circleStream.map((models) => models);
    } on RemoteDataException catch (e) {
      throw RemoteFailure(e.message);
    }
  }

  @override
  Future<void> inviteMember(String email) async {
    try {
      await dataSource.inviteMember(email);
    } on RemoteDataException catch (e) {
      throw RemoteFailure(e.message);
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    }
  }

  @override
  Future<void> setMemberSharing(String memberId, bool sharing) async {
    try {
      await dataSource.setMemberSharing(memberId, sharing);
    } on RemoteDataException catch (e) {
      throw RemoteFailure(e.message);
    }
  }

  @override
  Future<void> removeMember(String memberId) async {
    try {
      await dataSource.removeMember(memberId);
    } on RemoteDataException catch (e) {
      throw RemoteFailure(e.message);
    }
  }

  @override
  Future<String> generateTrackingLink() async {
    try {
      return await dataSource.generateTrackingLink();
    } on RemoteDataException catch (e) {
      throw RemoteFailure(e.message);
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    }
  }
}
