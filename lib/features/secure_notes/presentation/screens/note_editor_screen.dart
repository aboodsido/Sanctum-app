import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/secure_note.dart';
import '../bloc/secure_notes_bloc.dart';
import '../bloc/secure_notes_event.dart';
import '../bloc/secure_notes_state.dart';
import '../widgets/category_selector.dart';
import '../widgets/note_editor_header.dart';

class NoteEditorScreen extends StatefulWidget {
  final SecureNote? note;

  const NoteEditorScreen({super.key, this.note});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late NoteCategory _selectedCategory;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _contentController = TextEditingController(
      text: widget.note?.content ?? '',
    );
    _selectedCategory = widget.note?.category ?? NoteCategory.other;

    _titleController.addListener(_onTextChanged);
    _contentController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    if (!_hasChanges) {
      setState(() => _hasChanges = true);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<bool> _onWillPop() async {
    if (!_hasChanges) return true;

    final shouldPop = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: const Text('Discard changes?'),
        content: const Text(
          'You have unsaved changes. Do you want to discard them?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Discard'),
          ),
        ],
      ),
    );

    return shouldPop ?? false;
  }

  void _saveNote(BuildContext context) {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a title'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    final now = DateTime.now();
    final note = SecureNote(
      id: widget.note?.id ?? const Uuid().v4(),
      title: title,
      content: content,
      createdAt: widget.note?.createdAt ?? now,
      updatedAt: now,
      category: _selectedCategory,
    );

    if (widget.note == null) {
      context.read<SecureNotesBloc>().add(CreateNoteEvent(note));
    } else {
      context.read<SecureNotesBloc>().add(UpdateNoteEvent(note));
    }
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: const Text('Delete Note'),
        content: const Text('Are you sure you want to delete this note?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // Use the passed context to access the Bloc
              context.read<SecureNotesBloc>().add(
                DeleteNoteEvent(widget.note!.id),
              );
              Navigator.pop(dialogContext);
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SecureNotesBloc>(
      create: (context) => sl<SecureNotesBloc>(),
      child: BlocListener<SecureNotesBloc, SecureNotesState>(
        listener: (context, state) {
          if (state is NoteOperationSuccess) {
            Navigator.pop(context, true);
          } else if (state is SecureNotesOperationFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage),
                backgroundColor: AppColors.error,
              ),
            );
          } else if (state is SecureNotesError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        child: Builder(
          builder: (innerContext) {
            return WillPopScope(
              onWillPop: _onWillPop,
              child: Scaffold(
                body: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppColors.backgroundDark, AppColors.primaryDark],
                    ),
                  ),
                  child: SafeArea(
                    child: Column(
                      children: [
                        // Header
                        NoteEditorHeader(
                          isEditMode: widget.note != null,
                          onBack: () async {
                            if (await _onWillPop()) {
                              if (mounted) Navigator.pop(context);
                            }
                          },
                          onDelete: widget.note != null
                              ? () => _showDeleteDialog(innerContext)
                              : null,
                        ),

                        // Category Selector
                        CategorySelector(
                          selectedCategory: _selectedCategory,
                          onCategoryChanged: (category) {
                            setState(() {
                              _selectedCategory = category;
                              _hasChanges = true;
                            });
                          },
                        ),

                        // Editor
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              children: [
                                // Title Field
                                TextField(
                                  controller: _titleController,
                                  style: Theme.of(context).textTheme.titleLarge,
                                  decoration: const InputDecoration(
                                    hintText: 'Title',
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                  ),
                                  maxLines: null,
                                ),

                                const Divider(color: AppColors.divider),

                                const SizedBox(height: 8),

                                // Content Field
                                TextField(
                                  controller: _contentController,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                  decoration: const InputDecoration(
                                    hintText:
                                        'Start typing your secure note...',
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                  ),
                                  maxLines: null,
                                  minLines: 10,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                floatingActionButton: FloatingActionButton.extended(
                  onPressed: () => _saveNote(innerContext),
                  icon: const Icon(Icons.save_rounded),
                  label: const Text('Save'),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
