import '../entities/member.dart';

abstract class SharingRepository {
  /// Whether the current user is broadcasting their location.
  Future<bool> getLiveShareEnabled();
  Future<void> setLiveShareEnabled(bool enabled);

  /// Realtime stream of circle members (Firestore snapshot).
  Stream<List<Member>> get circleStream;

  /// Invite a new member by email.
  Future<void> inviteMember(String email);

  /// Toggle whether a specific member sees our location.
  Future<void> setMemberSharing(String memberId, bool sharing);

  /// Remove a member from the circle.
  Future<void> removeMember(String memberId);

  /// Generate a secure, expiring tracking link.
  Future<String> generateTrackingLink();
}
