import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/member.dart';

class MemberModel extends Member {
  const MemberModel({
    required super.id,
    required super.name,
    super.email,
    super.avatarUrl,
    required super.status,
    super.sharingWithMe,
    super.lastLocation,
  });

  factory MemberModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;

    MemberStatus status;
    switch (d['status'] as String? ?? 'offline') {
      case 'sharingLive':
        status = MemberStatus.sharingLive;
        break;
      case 'pendingInvite':
        status = MemberStatus.pendingInvite;
        break;
      default:
        status = MemberStatus.offline;
    }

    LocationSnapshot? snap;
    if (d['lastLocation'] != null) {
      final l = d['lastLocation'] as Map<String, dynamic>;
      snap = LocationSnapshot(
        latitude: (l['latitude'] as num).toDouble(),
        longitude: (l['longitude'] as num).toDouble(),
        updatedAt: (l['updatedAt'] as Timestamp).toDate(),
        address: l['address'] as String?,
      );
    }

    return MemberModel(
      id: doc.id,
      name: d['name'] as String,
      email: d['email'] as String?,
      avatarUrl: d['avatarUrl'] as String?,
      status: status,
      sharingWithMe: d['sharingWithMe'] as bool? ?? true,
      lastLocation: snap,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'name': name,
    if (email != null) 'email': email,
    if (avatarUrl != null) 'avatarUrl': avatarUrl,
    'status': status.name,
    'sharingWithMe': sharingWithMe,
    if (lastLocation != null)
      'lastLocation': {
        'latitude': lastLocation!.latitude,
        'longitude': lastLocation!.longitude,
        'updatedAt': Timestamp.fromDate(lastLocation!.updatedAt),
        if (lastLocation!.address != null) 'address': lastLocation!.address,
      },
  };
}
