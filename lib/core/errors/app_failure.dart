/// Base failure class for all application domain errors.
abstract class AppFailure implements Exception {
  final String message;
  final String? code;
  final dynamic cause;

  const AppFailure({required this.message, this.code, this.cause});

  @override
  String toString() => 'AppFailure(code: $code, message: $message)';
}

class NetworkFailure extends AppFailure {
  const NetworkFailure({
    super.message = 'Network connection issue. Please check your internet.',
    super.code = 'NETWORK_ERROR',
    super.cause,
  });
}

class ServerFailure extends AppFailure {
  final int? statusCode;

  const ServerFailure({
    super.message = 'Server encountered an issue. Please try again later.',
    super.code = 'SERVER_ERROR',
    this.statusCode,
    super.cause,
  });
}

class AuthFailure extends AppFailure {
  const AuthFailure({
    super.message = 'Authentication failed or session expired.',
    super.code = 'AUTH_ERROR',
    super.cause,
  });
}

class AgeVerificationFailure extends AppFailure {
  const AgeVerificationFailure({
    super.message = 'Access is restricted to adults aged 21 or older.',
    super.code = 'AGE_RESTRICTION_ERROR',
    super.cause,
  });
}

class StorageFailure extends AppFailure {
  const StorageFailure({
    super.message = 'Failed to read or write local storage securely.',
    super.code = 'STORAGE_ERROR',
    super.cause,
  });
}

class ValidationFailure extends AppFailure {
  const ValidationFailure({
    required super.message,
    super.code = 'VALIDATION_ERROR',
    super.cause,
  });
}

class PermissionFailure extends AppFailure {
  const PermissionFailure({
    super.message =
        'You do not currently have permission to perform this action.',
    super.code = 'PERMISSION_DENIED',
    super.cause,
  });
}

class AccountModerationFailure extends AppFailure {
  final String accountStatus;
  final String? reason;
  final DateTime? suspendedUntil;

  const AccountModerationFailure({
    required this.accountStatus,
    this.reason,
    this.suspendedUntil,
    super.message =
        'Account access is currently restricted by moderation guidelines.',
    super.code = 'ACCOUNT_MODERATED',
    super.cause,
  });
}

class MessageModerationFailure extends AppFailure {
  final String? categoryName;
  final String? severityLevel;
  final String? sanitizedText;
  final bool shouldRetainInput;

  const MessageModerationFailure({
    required super.message,
    super.code = 'MESSAGE_MODERATED',
    this.categoryName,
    this.severityLevel,
    this.sanitizedText,
    this.shouldRetainInput = true,
    super.cause,
  });
}

class UnexpectedFailure extends AppFailure {
  const UnexpectedFailure({
    super.message = 'An unexpected error occurred. Please retry.',
    super.code = 'UNEXPECTED_ERROR',
    super.cause,
  });
}

/// Transforms raw exceptions into user-friendly AppFailures without exposing
/// internal technical details, stack traces, or raw Firestore permission errors.
AppFailure sanitizeAppError(
  dynamic error, {
  String fallbackMessage = 'Unable to complete request. Please try again.',
}) {
  if (error is AppFailure) return error;

  final str = error.toString().toLowerCase();
  if (str.contains('permission-denied') ||
      str.contains('permission_denied') ||
      str.contains('missing or insufficient permissions')) {
    return const PermissionFailure(
      message: 'You do not currently have permission to perform this action.',
    );
  }
  if (str.contains('network') ||
      str.contains('socketexception') ||
      str.contains('unavailable') ||
      str.contains('connection')) {
    return const NetworkFailure(
      message: 'Please check your internet connection and try again.',
    );
  }
  if (str.contains('unauthenticated') ||
      str.contains('auth/') ||
      str.contains('session expired')) {
    return const AuthFailure(
      message: 'Authentication session expired. Please sign in again.',
    );
  }
  return UnexpectedFailure(message: fallbackMessage, cause: error);
}
