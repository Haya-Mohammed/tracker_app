import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/constants.dart';
import '../../core/errors/exceptions.dart';
import '../models/member_model.dart';

abstract class SharingDataSource {
  Stream<List<MemberModel>> get circleStream;
  Future<void> inviteMember(String email);
  Future<void> setMemberSharing(String memberId, bool sharing);
  Future<void> removeMember(String memberId);
  Future<String> generateTrackingLink();
}

class SharingDataSourceImpl implements SharingDataSource {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  SharingDataSourceImpl({required this.firestore, required this.auth});

  String get _uid {
    final uid = auth.currentUser?.uid;
    if (uid == null) throw const AuthException('User not signed in.');
    return uid;
  }

  CollectionReference<Map<String, dynamic>> get _circleRef => firestore
      .collection(AppConstants.usersCollection)
      .doc(_uid)
      .collection(AppConstants.circleCollection);

  @override
  Stream<List<MemberModel>> get circleStream {
    try {
      return _circleRef.snapshots().map(
        (snap) => snap.docs.map(MemberModel.fromFirestore).toList(),
      );
    } on FirebaseException catch (e) {
      throw RemoteDataException(e.message ?? 'Circle stream failed.');
    }
  }

  @override
  Future<void> inviteMember(String email) async {
    try {
      // Write a pending-invite document; a Cloud Function or the invitee's
      // app will accept it and update the status to sharingLive.
      await _circleRef.add({
        'email': email,
        'name': email.split('@').first,
        'status': 'pendingInvite',
        'sharingWithMe': false,
        'invitedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw RemoteDataException(e.message ?? 'Invite failed.');
    }
  }

  @override
  Future<void> setMemberSharing(String memberId, bool sharing) async {
    try {
      await _circleRef.doc(memberId).update({'sharingWithMe': sharing});
    } on FirebaseException catch (e) {
      throw RemoteDataException(e.message ?? 'Update sharing failed.');
    }
  }

  @override
  Future<void> removeMember(String memberId) async {
    try {
      await _circleRef.doc(memberId).delete();
    } on FirebaseException catch (e) {
      throw RemoteDataException(e.message ?? 'Remove member failed.');
    }
  }

  @override
  Future<String> generateTrackingLink() async {
    try {
      final expiry = DateTime.now().add(AppConstants.trackingLinkExpiry);
      final linkDoc = await firestore.collection('tracking_links').add({
        'ownerId': _uid,
        'createdAt': FieldValue.serverTimestamp(),
        'expiresAt': Timestamp.fromDate(expiry),
        'active': true,
      });
      // In production this would be a Firebase Dynamic Link or a custom domain.
      return 'https://locationtracker.app/live/${linkDoc.id}';
    } on FirebaseException catch (e) {
      throw RemoteDataException(e.message ?? 'Link generation failed.');
    }
  }
}
