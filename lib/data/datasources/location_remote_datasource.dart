import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/constants.dart';
import '../../core/errors/exceptions.dart';
import '../models/location_model.dart';

abstract class LocationRemoteDataSource {
  Future<void> uploadLocation(LocationModel location);
  Future<List<LocationModel>> fetchHistory({required DateTime from, required DateTime to});
}

class LocationRemoteDataSourceImpl implements LocationRemoteDataSource {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  LocationRemoteDataSourceImpl({required this.firestore, required this.auth});

  CollectionReference<Map<String, dynamic>> get _locationsRef {
    final uid = auth.currentUser?.uid;
    if (uid == null) throw const AuthException('User not signed in.');
    return firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .collection(AppConstants.locationsCollection);
  }

  @override
  Future<void> uploadLocation(LocationModel location) async {
    try {
      await _locationsRef.doc(location.id).set(location.toFirestore(), SetOptions(merge: true));
    } on FirebaseException catch (e) {
      throw RemoteDataException(e.message ?? 'Firestore write failed.');
    }
  }

  @override
  Future<List<LocationModel>> fetchHistory({required DateTime from, required DateTime to}) async {
    try {
      final snap = await _locationsRef
          .where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
          .where('timestamp', isLessThanOrEqualTo: Timestamp.fromDate(to))
          .orderBy('timestamp', descending: false)
          .get();

      return snap.docs.map(LocationModel.fromFirestore).toList();
    } on FirebaseException catch (e) {
      throw RemoteDataException(e.message ?? 'Firestore read failed.');
    }
  }
}
