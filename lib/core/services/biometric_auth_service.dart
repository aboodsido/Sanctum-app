import 'package:flutter/services.dart';
import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:local_auth/local_auth.dart';

import '../error/exceptions.dart';

/// Service for handling biometric authentication
class BiometricAuthService {
  final LocalAuthentication _localAuth = LocalAuthentication();

  /// Check if biometric authentication is available on the device
  Future<bool> isBiometricAvailable() async {
    try {
      final bool canAuthenticateWithBiometrics =
          await _localAuth.canCheckBiometrics;
      final bool canAuthenticate =
          canAuthenticateWithBiometrics || await _localAuth.isDeviceSupported();
      return canAuthenticate;
    } on PlatformException catch (e) {
      throw BiometricException(
        message: 'Error checking biometric availability',
        code: 'BIOMETRIC_CHECK_ERROR',
        originalError: e,
      );
    }
  }

  /// Get list of available biometric types
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } on PlatformException catch (e) {
      throw BiometricException(
        message: 'Error getting available biometrics',
        code: 'BIOMETRIC_LIST_ERROR',
        originalError: e,
      );
    }
  }

  /// Authenticate using biometrics
  Future<bool> authenticate({
    String localizedReason = 'Please authenticate to access your secure notes',
    bool useErrorDialogs = true,
    bool stickyAuth = true,
  }) async {
    try {
      final bool isAvailable = await isBiometricAvailable();

      if (!isAvailable) {
        throw BiometricException(
          message: 'Biometric authentication is not available',
          code: 'BIOMETRIC_NOT_AVAILABLE',
        );
      }

      final authenticated = await _localAuth.authenticate(
        localizedReason: localizedReason,
        options: AuthenticationOptions(
          useErrorDialogs: useErrorDialogs,
          stickyAuth: stickyAuth,
          biometricOnly: false, // Allow PIN/Pattern as fallback
        ),
      );

      if (!authenticated) {
        // User cancelled or failed multiple times (though local_auth usually throws on cancel)
        // If it strictly returns false without throwing, it's usually a simple failure or cancel.
        return false;
      }

      return true;
    } on PlatformException catch (e) {
      // Map specific PlatformExceptions to our BiometricException
      String code = 'BIOMETRIC_FAILED';

      if (e.code == auth_error.notAvailable) {
        code = 'BIOMETRIC_NOT_AVAILABLE';
      } else if (e.code == auth_error.notEnrolled) {
        code = 'BIOMETRIC_NOT_ENROLLED';
      } else if (e.code == auth_error.lockedOut ||
          e.code == auth_error.permanentlyLockedOut) {
        code = 'BIOMETRIC_LOCKED_OUT';
      } else if (e.code == auth_error.otherOperatingSystem) {
        code = 'BIOMETRIC_PLATFORM_ERROR';
      } else if (e.code == auth_error.passcodeNotSet) {
        code = 'BIOMETRIC_PASSCODE_NOT_SET';
      }
      // Some error codes might not be available in all versions or platforms,
      // keeping the most common ones.

      throw BiometricException(
        message: e.message ?? 'Authentication error',
        code: code,
        originalError: e,
      );
    } catch (e) {
      if (e is BiometricException) rethrow;
      throw BiometricException(
        message: 'Unexpected authentication error',
        code: 'BIOMETRIC_UNKNOWN_ERROR',
        originalError: e,
      );
    }
  }

  /// Stop authentication
  Future<void> stopAuthentication() async {
    try {
      await _localAuth.stopAuthentication();
    } catch (e) {
      // We generally don't want to crash app here
      print('Error stopping authentication: $e');
    }
  }

  /// Get biometric type name for display
  String getBiometricTypeName(BiometricType type) {
    switch (type) {
      case BiometricType.face:
        return 'Face ID';
      case BiometricType.fingerprint:
        return 'Fingerprint';
      case BiometricType.iris:
        return 'Iris';
      case BiometricType.strong:
        return 'Strong Biometric';
      case BiometricType.weak:
        return 'Weak Biometric';
    }
  }
}
