import 'package:equatable/equatable.dart';

import '../../../domain/entities/member.dart';

abstract class SharingState extends Equatable {
  const SharingState();
  @override
  List<Object?> get props => [];
}

class SharingInitial extends SharingState {
  const SharingInitial();
}

class SharingLoading extends SharingState {
  const SharingLoading();
}

class SharingLoaded extends SharingState {
  final bool liveShareEnabled;
  final List<Member> circle;
  final String? generatedLink;

  const SharingLoaded({required this.liveShareEnabled, required this.circle, this.generatedLink});

  SharingLoaded copyWith({bool? liveShareEnabled, List<Member>? circle, String? generatedLink}) =>
      SharingLoaded(
        liveShareEnabled: liveShareEnabled ?? this.liveShareEnabled,
        circle: circle ?? this.circle,
        generatedLink: generatedLink ?? this.generatedLink,
      );

  @override
  List<Object?> get props => [liveShareEnabled, circle, generatedLink];
}

class SharingError extends SharingState {
  final String message;
  const SharingError(this.message);
  @override
  List<Object?> get props => [message];
}
