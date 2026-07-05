import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/failures.dart';
import '../../../domain/entities/member.dart';
import '../../../domain/repositories/sharing_repository.dart';
import 'sharing_state.dart';

class SharingCubit extends Cubit<SharingState> {
  final SharingRepository _repository;
  StreamSubscription<List<Member>>? _circleSub;

  SharingCubit({required SharingRepository repository})
    : _repository = repository,
      super(const SharingInitial());

  Future<void> initialize() async {
    emit(const SharingLoading());
    try {
      final liveShare = await _repository.getLiveShareEnabled();
      emit(SharingLoaded(liveShareEnabled: liveShare, circle: []));
      _subscribeToCircle();
    } on RemoteFailure catch (e) {
      emit(SharingError(e.message));
    }
  }

  Future<void> toggleLiveShare() async {
    if (state is! SharingLoaded) return;
    final current = state as SharingLoaded;
    final next = !current.liveShareEnabled;
    await _repository.setLiveShareEnabled(next);
    emit(current.copyWith(liveShareEnabled: next));
  }

  Future<void> inviteMember(String email) async {
    try {
      await _repository.inviteMember(email);
    } on RemoteFailure catch (e) {
      emit(SharingError(e.message));
    } on AuthFailure catch (e) {
      emit(SharingError(e.message));
    }
  }

  Future<void> toggleMemberSharing(String memberId, bool sharing) async {
    try {
      await _repository.setMemberSharing(memberId, sharing);
    } on RemoteFailure catch (e) {
      emit(SharingError(e.message));
    }
  }

  Future<void> removeMember(String memberId) async {
    try {
      await _repository.removeMember(memberId);
    } on RemoteFailure catch (e) {
      emit(SharingError(e.message));
    }
  }

  Future<void> generateLink() async {
    try {
      final link = await _repository.generateTrackingLink();
      if (state is SharingLoaded) {
        emit((state as SharingLoaded).copyWith(generatedLink: link));
      }
    } on RemoteFailure catch (e) {
      emit(SharingError(e.message));
    } on AuthFailure catch (e) {
      emit(SharingError(e.message));
    }
  }

  void _subscribeToCircle() {
    _circleSub?.cancel();
    _circleSub = _repository.circleStream.listen((members) {
      if (state is SharingLoaded) {
        emit((state as SharingLoaded).copyWith(circle: members));
      }
    }, onError: (e) => emit(SharingError(e.toString())));
  }

  @override
  Future<void> close() {
    _circleSub?.cancel();
    return super.close();
  }
}
