import 'package:equatable/equatable.dart';

enum MemberStatus { sharingLive, offline, pendingInvite }

class Member extends Equatable {
  final String id;
  final String name;
  final String? email;
  final String? avatarUrl;
  final MemberStatus status;
  final bool sharingWithMe;
  final LocationSnapshot? lastLocation;

  const Member({
    required this.id,
    required this.name,
    this.email,
    this.avatarUrl,
    required this.status,
    this.sharingWithMe = true,
    this.lastLocation,
  });

  Member copyWith({bool? sharingWithMe}) => Member(
    id: id,
    name: name,
    email: email,
    avatarUrl: avatarUrl,
    status: status,
    sharingWithMe: sharingWithMe ?? this.sharingWithMe,
    lastLocation: lastLocation,
  );

  @override
  List<Object?> get props => [id, name, email, status, sharingWithMe];
}

class LocationSnapshot extends Equatable {
  final double latitude;
  final double longitude;
  final DateTime updatedAt;
  final String? address;

  const LocationSnapshot({
    required this.latitude,
    required this.longitude,
    required this.updatedAt,
    this.address,
  });

  @override
  List<Object?> get props => [latitude, longitude, updatedAt];
}
