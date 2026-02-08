import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/constants/app_colors.dart';

class EmptyNotesState extends StatelessWidget {
  final bool hasFilters;

  const EmptyNotesState({super.key, required this.hasFilters});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.cardDark.withOpacity(0.5),
              shape: BoxShape.circle,
            ),
            child: Icon(
              hasFilters ? Icons.search_off_rounded : Icons.note_add_rounded,
              size: 64,
              color: AppColors.textGray,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            hasFilters ? 'No notes found' : 'No notes yet',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              hasFilters
                  ? 'Try adjusting your search or filters'
                  : 'Tap the + button to create your first secure note',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ).animate().fadeIn(duration: 600.ms),
    );
  }
}
