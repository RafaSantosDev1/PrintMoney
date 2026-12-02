/// Base exception for all HTTP/API communication failures.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.code,
    this.details,
  });

  final String message;
  final int? statusCode;
  final String? code;
  final Object? details;

  @override
  String toString() {
    final statusPart = statusCode != null ? ' (HTTP $statusCode)' : '';
    final codePart = code != null ? ' [$code]' : '';
    return 'ApiException$statusPart$codePart: $message';
  }
}

class NetworkException extends ApiException {
  const NetworkException({
    super.message = 'Unable to reach the server. Check your connection.',
    super.details,
  }) : super(code: 'NETWORK_ERROR');
}

class RequestTimeoutException extends ApiException {
  const RequestTimeoutException({
    super.message = 'The request timed out. Please try again.',
    super.details,
  }) : super(code: 'TIMEOUT_ERROR');
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException({
    super.message = 'Authentication is required to access this resource.',
    super.details,
  }) : super(statusCode: 401, code: 'UNAUTHORIZED');
}

class ForbiddenException extends ApiException {
  const ForbiddenException({
    super.message = 'You do not have permission to perform this action.',
    super.details,
  }) : super(statusCode: 403, code: 'FORBIDDEN');
}

class NotFoundException extends ApiException {
  const NotFoundException({
    super.message = 'The requested resource was not found.',
    super.details,
  }) : super(statusCode: 404, code: 'NOT_FOUND');
}

class ValidationException extends ApiException {
  const ValidationException({
    super.message = 'The submitted data is invalid.',
    super.statusCode = 400,
    super.details,
  }) : super(code: 'VALIDATION_ERROR');
}

class ServerException extends ApiException {
  const ServerException({
    super.message = 'An unexpected server error occurred.',
    super.statusCode = 500,
    super.details,
  }) : super(code: 'SERVER_ERROR');
}
