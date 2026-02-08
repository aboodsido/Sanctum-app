import 'exceptions.dart';
import 'failures.dart';

/// Utility class to map exceptions to failures
class ErrorHandler {
  /// Convert exception to failure
  static Failure handleException(dynamic error) {
    if (error is StorageException) {
      return StorageFailure(message: error.message, code: error.code);
    } else if (error is BiometricException) {
      return BiometricFailure(message: error.message, code: error.code);
    } else if (error is DataParsingException) {
      return DataParsingFailure(message: error.message, code: error.code);
    } else if (error is NoteNotFoundException) {
      return NoteNotFoundFailure(message: error.message, code: error.code);
    } else if (error is ValidationException) {
      return ValidationFailure(message: error.message, code: error.code);
    } else if (error is NetworkException) {
      return NetworkFailure(message: error.message, code: error.code);
    } else if (error is AppException) {
      return UnknownFailure(message: error.message, code: error.code);
    } else {
      // Handle generic exceptions
      return UnknownFailure(message: error.toString());
    }
  }

  /// Get user-friendly error message
  static String getUserMessage(dynamic error) {
    final failure = handleException(error);
    return failure.userMessage;
  }
}
