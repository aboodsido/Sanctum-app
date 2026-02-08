import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class NoteEditorHeader extends StatelessWidget {
  final bool isEditMode;
  final VoidCallback onBack;
  final VoidCallback? onDelete;

  const NoteEditorHeader({
    super.key,
    required this.isEditMode,
    required this.onBack,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          Expanded(
            child: Text(
              isEditMode ? 'Edit Note' : 'New Note',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          if (isEditMode && onDelete != null)
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline_rounded),
              color: AppColors.error,
            ),
        ],
      ),
    );
  }
}
