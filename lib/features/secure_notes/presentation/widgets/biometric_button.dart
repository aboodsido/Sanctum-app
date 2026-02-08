import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/constants/app_colors.dart';

class BiometricButton extends StatelessWidget {
  final bool isAvailable;
  final bool isAuthenticating;
  final VoidCallback onTap;

  const BiometricButton({
    super.key,
    required this.isAvailable,
    required this.isAuthenticating,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isAvailable && !isAuthenticating ? onTap : null,
      child:
          Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: isAvailable
                      ? AppColors.primaryGradient
                      : const LinearGradient(
                          colors: [AppColors.textGray, AppColors.textGray],
                        ),
                  boxShadow: [
                    if (isAvailable)
                      BoxShadow(
                        color: AppColors.accent.withOpacity(0.4),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                  ],
                ),
                child: Icon(
                  Icons.fingerprint_rounded,
                  size: 50,
                  color: isAvailable
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                ),
              )
              .animate(onPlay: (controller) => controller.repeat())
              .shimmer(
                delay: 1000.ms,
                duration: 2000.ms,
                color: AppColors.accentLight.withOpacity(0.3),
              ),
    );
  }
}
