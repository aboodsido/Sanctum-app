import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/error/error_handler.dart';
import '../../../../core/services/biometric_auth_service.dart';
import '../widgets/app_logo.dart';
import '../widgets/auth_status_message.dart';
import '../widgets/biometric_button.dart';
import 'notes_list_screen.dart';

class BiometricLockScreen extends StatefulWidget {
  const BiometricLockScreen({super.key});

  @override
  State<BiometricLockScreen> createState() => _BiometricLockScreenState();
}

class _BiometricLockScreenState extends State<BiometricLockScreen> {
  final BiometricAuthService _biometricService = BiometricAuthService();
  bool _isAuthenticating = false;
  String _statusMessage = 'Tap to unlock';
  bool _isBiometricAvailable = false;

  @override
  void initState() {
    super.initState();
    _checkBiometricAvailability();
  }

  Future<void> _checkBiometricAvailability() async {
    final isAvailable = await _biometricService.isBiometricAvailable();
    setState(() {
      _isBiometricAvailable = isAvailable;
      if (!isAvailable) {
        _statusMessage = 'Biometric not available';
      }
    });
  }

  Future<void> _authenticate() async {
    if (!_isBiometricAvailable || _isAuthenticating) return;

    setState(() {
      _isAuthenticating = true;
      _statusMessage = 'Authenticating...';
    });

    try {
      final authenticated = await _biometricService.authenticate(
        localizedReason: 'Unlock your secure notes vault',
      );

      if (authenticated && mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const NotesListScreen()),
        );
      } else {
        setState(() {
          _statusMessage = 'Authentication failed. Try again';
          _isAuthenticating = false;
        });
      }
    } catch (e) {
      final String errorMessage = ErrorHandler.getUserMessage(e);
      setState(() {
        _statusMessage = errorMessage;
        _isAuthenticating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.backgroundDark,
              AppColors.primaryDark,
              AppColors.primaryLight,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // App Logo
                const AppLogo(),
                const SizedBox(height: 40),

                // App Title
                Text(
                      'Secure Vault',
                      style: Theme.of(context).textTheme.displayMedium
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                    )
                    .animate()
                    .fadeIn(delay: 400.ms, duration: 600.ms)
                    .slideY(begin: 0.3, end: 0),

                const SizedBox(height: 12),

                Text(
                  'Your private notes, protected',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ).animate().fadeIn(delay: 600.ms, duration: 600.ms),

                const SizedBox(height: 80),

                // Biometric Button
                BiometricButton(
                  isAvailable: _isBiometricAvailable,
                  isAuthenticating: _isAuthenticating,
                  onTap: _authenticate,
                ),

                const SizedBox(height: 24),

                // Status Message
                AuthStatusMessage(
                  message: _statusMessage,
                  isAuthenticating: _isAuthenticating,
                ),

                const SizedBox(height: 60),

                // Info Text
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    _isBiometricAvailable
                        ? 'Use your fingerprint or face to unlock'
                        : 'Biometric authentication is not available on this device',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: AppColors.textGray),
                    textAlign: TextAlign.center,
                  ).animate().fadeIn(delay: 1000.ms, duration: 600.ms),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
