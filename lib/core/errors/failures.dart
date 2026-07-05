import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);
  @override
  List<Object?> get props => [message];
}

class LocationFailure extends Failure {
  const LocationFailure(super.message);
}

class RemoteFailure extends Failure {
  const RemoteFailure(super.message);
}

class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

class PermissionFailure extends Failure {
  const PermissionFailure(super.message);
}

class AuthFailure extends Failure {
  const AuthFailure(super.message);
}
