import 'package:equatable/equatable.dart';

/// Base class for all failures
abstract class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure({required this.message, this.code});

  @override
  List<Object?> get props => [message, code];

  /// Get user-friendly error message
  String get userMessage => message;
}

/// Storage related failures
class StorageFailure extends Failure {
  const StorageFailure({required super.message, super.code});

  @override
  String get userMessage {
    switch (code) {
      case 'STORAGE_READ_ERROR':
        return 'Failed to read your notes. Please try again.';
      case 'STORAGE_WRITE_ERROR':
        return 'Failed to save your note. Please try again.';
      case 'STORAGE_DELETE_ERROR':
        return 'Failed to delete the note. Please try again.';
      case 'STORAGE_PERMISSION_DENIED':
        return 'Storage permission denied. Please grant storage access.';
      default:
        return 'A storage error occurred. Please try again.';
    }
  }
}

/// Biometric authentication failures
class BiometricFailure extends Failure {
  const BiometricFailure({required super.message, super.code});

  @override
  String get userMessage {
    switch (code) {
      case 'BIOMETRIC_NOT_AVAILABLE':
        return 'Biometric authentication is not available on this device.';
      case 'BIOMETRIC_NOT_ENROLLED':
        return 'No biometric data enrolled. Please set up biometrics in your device settings.';
      case 'BIOMETRIC_LOCKED_OUT':
        return 'Too many failed attempts. Please try again later.';
      case 'BIOMETRIC_CANCELLED':
        return 'Authentication cancelled.';
      case 'BIOMETRIC_FAILED':
        return 'Authentication failed. Please try again.';
      default:
        return 'Biometric authentication error. Please try again.';
    }
  }
}

/// Data parsing failures
class DataParsingFailure extends Failure {
  const DataParsingFailure({required super.message, super.code});

  @override
  String get userMessage {
    return 'Failed to process your data. Your notes may be corrupted.';
  }
}

/// Note not found failure
class NoteNotFoundFailure extends Failure {
  const NoteNotFoundFailure({super.message = 'Note not found', super.code});

  @override
  String get userMessage {
    return 'The requested note could not be found.';
  }
}

/// Validation failures
class ValidationFailure extends Failure {
  const ValidationFailure({required super.message, super.code});

  @override
  String get userMessage => message;
}

/// Network failures (for future use)
class NetworkFailure extends Failure {
  const NetworkFailure({required super.message, super.code});

  @override
  String get userMessage {
    switch (code) {
      case 'NO_INTERNET':
        return 'No internet connection. Please check your network.';
      case 'TIMEOUT':
        return 'Request timed out. Please try again.';
      case 'SERVER_ERROR':
        return 'Server error. Please try again later.';
      default:
        return 'Network error. Please check your connection.';
    }
  }
}

/// Unknown/Unexpected failures
class UnknownFailure extends Failure {
  const UnknownFailure({
    super.message = 'An unexpected error occurred',
    super.code,
  });

  @override
  String get userMessage {
    return 'Something went wrong. Please try again.';
  }
}
