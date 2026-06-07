sealed class Failure {
  final String message;
  const Failure(this.message);
}

final class ServerFailure extends Failure {
  final int? statusCode;
  const ServerFailure(super.message, {this.statusCode});
}

final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection']);
}

final class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Authentication failed']);
}

final class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Cache error']);
}

bool isMissingTenantFailure(Failure failure) {
  return failure is ServerFailure && failure.statusCode == 403;
}

const missingTenantUserMessage =
    'Create an organization from the Organization tab before continuing.';
