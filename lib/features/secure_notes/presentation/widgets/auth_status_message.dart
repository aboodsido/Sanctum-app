import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/constants/app_colors.dart';

class AuthStatusMessage extends StatelessWidget {
  final String message;
  final bool isAuthenticating;

  const AuthStatusMessage({
    super.key,
    required this.message,
    required this.isAuthenticating,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: isAuthenticating
                ? AppColors.accent
                : AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ).animate().fadeIn(delay: 800.ms, duration: 600.ms),

        if (isAuthenticating) ...[
          const SizedBox(height: 20),
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
          ).animate().fadeIn(),
        ],
      ],
    );
  }
}
