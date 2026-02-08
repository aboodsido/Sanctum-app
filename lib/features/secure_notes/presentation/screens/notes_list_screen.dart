import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/secure_note.dart';
import '../bloc/secure_notes_bloc.dart';
import '../bloc/secure_notes_event.dart';
import '../bloc/secure_notes_state.dart';
import '../widgets/category_filter_chip.dart';
import '../widgets/empty_notes_state.dart';
import '../widgets/error_notes_state.dart';
import '../widgets/note_card.dart';
import '../widgets/notes_list_header.dart';
import '../widgets/notes_search_bar.dart';
import 'note_editor_screen.dart';

class NotesListScreen extends StatelessWidget {
  const NotesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<SecureNotesBloc>()..add(LoadNotes()),
      child: const _NotesListView(),
    );
  }
}

class _NotesListView extends StatefulWidget {
  const _NotesListView();

  @override
  State<_NotesListView> createState() => _NotesListViewState();
}

class _NotesListViewState extends State<_NotesListView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
              NotesListHeader(
                onRefresh: () =>
                    context.read<SecureNotesBloc>().add(LoadNotes()),
              ),

              // Search Bar
              NotesSearchBar(
                controller: _searchController,
                onChanged: (value) {
                  context.read<SecureNotesBloc>().add(SearchNotesEvent(value));
                },
                onClear: () {
                  _searchController.clear();
                  context.read<SecureNotesBloc>().add(ClearSearchEvent());
                },
              ),

              // Category Filters
              _buildCategoryFilters(),

              // Notes List
              Expanded(
                child: BlocConsumer<SecureNotesBloc, SecureNotesState>(
                  listener: (context, state) {
                    if (state is SecureNotesError) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(state.message),
                          backgroundColor: AppColors.error,
                        ),
                      );
                    } else if (state is NoteOperationSuccess) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(state.message),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    } else if (state is SecureNotesOperationFailure) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(state.errorMessage),
                          backgroundColor: AppColors.error,
                        ),
                      );
                    }
                  },
                  builder: (context, state) {
                    if (state is SecureNotesLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.accent,
                          ),
                        ),
                      );
                    } else if (state is SecureNotesLoaded) {
                      final notes = state.filteredNotes;

                      if (notes.isEmpty) {
                        return EmptyNotesState(
                          hasFilters:
                              state.searchQuery != null ||
                              state.filterCategory != null,
                        );
                      }

                      return _buildNotesList(notes);
                    } else if (state is SecureNotesError) {
                      return ErrorNotesState(
                        message: state.message,
                        onRetry: () =>
                            context.read<SecureNotesBloc>().add(LoadNotes()),
                      );
                    }

                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToEditor(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Note'),
      ).animate().scale(delay: 600.ms, duration: 300.ms),
    );
  }

  Widget _buildCategoryFilters() {
    return BlocBuilder<SecureNotesBloc, SecureNotesState>(
      builder: (context, state) {
        final selectedCategory = state is SecureNotesLoaded
            ? state.filterCategory
            : null;

        return SizedBox(
          height: 50,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            children: [
              CategoryFilterChip(
                label: 'All',
                isSelected: selectedCategory == null,
                onTap: () {
                  context.read<SecureNotesBloc>().add(
                    ClearCategoryFilterEvent(),
                  );
                },
              ),
              ...NoteCategory.values.map((category) {
                return CategoryFilterChip(
                  label: '${category.emoji} ${category.displayName}',
                  isSelected: selectedCategory == category,
                  onTap: () {
                    context.read<SecureNotesBloc>().add(
                      FilterNotesByCategoryEvent(category),
                    );
                  },
                );
              }),
            ],
          ),
        ).animate().fadeIn(delay: 400.ms, duration: 400.ms);
      },
    );
  }

  Widget _buildNotesList(List<SecureNote> notes) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: notes.length,
      itemBuilder: (context, index) {
        final note = notes[index];
        return NoteCard(
              note: note,
              onTap: () => _navigateToEditor(context, note: note),
              onDelete: () => _showDeleteDialog(context, note.id),
            )
            .animate()
            .fadeIn(delay: (100 * index).ms, duration: 300.ms)
            .slideX(begin: 0.2, end: 0);
      },
    );
  }

  void _navigateToEditor(BuildContext context, {SecureNote? note}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => NoteEditorScreen(note: note)),
    );

    if (result == true && context.mounted) {
      context.read<SecureNotesBloc>().add(LoadNotes());
    }
  }

  void _showDeleteDialog(BuildContext context, String noteId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: const Text('Delete Note'),
        content: const Text(
          'Are you sure you want to delete this note? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<SecureNotesBloc>().add(DeleteNoteEvent(noteId));
              Navigator.pop(dialogContext);
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
