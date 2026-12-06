import 'package:equatable/equatable.dart';

/// Base failure class for domain-level error handling.
abstract class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'Media permission was denied.']);
}

class StorageFailure extends Failure {
  const StorageFailure([super.message = 'Storage operation failed.']);
}

class VaultSecurityFailure extends Failure {
  const VaultSecurityFailure([super.message = 'Authentication failed.']);
}

class MediaActionFailure extends Failure {
  const MediaActionFailure([super.message = 'Unable to perform media action.']);
}
