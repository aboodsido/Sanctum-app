/// Base class for all custom exceptions
abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  AppException({required this.message, this.code, this.originalError});

  @override
  String toString() => message;
}

/// Storage related exceptions
class StorageException extends AppException {
  StorageException({required super.message, super.code, super.originalError});
}

/// Biometric authentication exceptions
class BiometricException extends AppException {
  BiometricException({required super.message, super.code, super.originalError});
}

/// Data parsing exceptions
class DataParsingException extends AppException {
  DataParsingException({
    required super.message,
    super.code,
    super.originalError,
  });
}

/// Note not found exception
class NoteNotFoundException extends AppException {
  NoteNotFoundException({
    super.message = 'Note not found',
    super.code,
    super.originalError,
  });
}

/// Validation exceptions
class ValidationException extends AppException {
  ValidationException({
    required super.message,
    super.code,
    super.originalError,
  });
}

/// Network/Connectivity exceptions (for future use)
class NetworkException extends AppException {
  NetworkException({required super.message, super.code, super.originalError});
}

/// Unknown/Unexpected exceptions
class UnknownException extends AppException {
  UnknownException({
    super.message = 'An unexpected error occurred',
    super.code,
    super.originalError,
  });
}
