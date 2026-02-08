import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/error_handler.dart';
import '../../domain/usecases/note_usecases.dart';
import 'secure_notes_event.dart';
import 'secure_notes_state.dart';

/// BLoC for managing secure notes
class SecureNotesBloc extends Bloc<SecureNotesEvent, SecureNotesState> {
  final GetAllNotes getAllNotes;
  final CreateNote createNote;
  final UpdateNote updateNote;
  final DeleteNote deleteNote;
  final SearchNotes searchNotes;
  final GetNotesByCategory getNotesByCategory;

  SecureNotesBloc({
    required this.getAllNotes,
    required this.createNote,
    required this.updateNote,
    required this.deleteNote,
    required this.searchNotes,
    required this.getNotesByCategory,
  }) : super(SecureNotesInitial()) {
    on<LoadNotes>(_onLoadNotes);
    on<CreateNoteEvent>(_onCreateNote);
    on<UpdateNoteEvent>(_onUpdateNote);
    on<DeleteNoteEvent>(_onDeleteNote);
    on<SearchNotesEvent>(_onSearchNotes);
    on<ClearSearchEvent>(_onClearSearch);
    on<FilterNotesByCategoryEvent>(_onFilterByCategory);
    on<ClearCategoryFilterEvent>(_onClearCategoryFilter);
  }

  Future<void> _onLoadNotes(
    LoadNotes event,
    Emitter<SecureNotesState> emit,
  ) async {
    emit(SecureNotesLoading());
    try {
      final notes = await getAllNotes();
      emit(SecureNotesLoaded(notes: notes));
    } catch (e) {
      final errorMessage = ErrorHandler.getUserMessage(e);
      emit(SecureNotesError(errorMessage));
    }
  }

  Future<void> _onCreateNote(
    CreateNoteEvent event,
    Emitter<SecureNotesState> emit,
  ) async {
    try {
      await createNote(event.note);
      emit(const NoteOperationSuccess('Note created successfully'));
      // Reload to show updated list
      final updatedNotes = await getAllNotes();

      // Preserve current filters if in loaded state
      if (state is SecureNotesLoaded) {
        final currentState = state as SecureNotesLoaded;
        emit(
          SecureNotesLoaded(
            notes: updatedNotes,
            searchQuery: currentState.searchQuery,
            filterCategory: currentState.filterCategory,
          ),
        );
      } else {
        emit(SecureNotesLoaded(notes: updatedNotes));
      }
    } catch (e) {
      final errorMessage = ErrorHandler.getUserMessage(e);
      if (state is SecureNotesLoaded) {
        final currentState = state as SecureNotesLoaded;
        emit(
          SecureNotesOperationFailure(
            notes: currentState.notes,
            errorMessage: errorMessage,
            searchQuery: currentState.searchQuery,
            filterCategory: currentState.filterCategory,
          ),
        );
        // Re-emit loaded state after a frame to clear the error?
        // No, let the UI handle the transient message (SnackBar).
        // The BlocListener will show the SnackBar.
        // We can revert to normal loaded state to be "clean" after.
        // But emit() is synchronous for Bloc.
        // Let's just emit the failure state. The UI treats it as Loaded + Error.
        // If we want to "acknowledge" the error, we could re-emit normal Loaded.
      } else {
        emit(SecureNotesError(errorMessage));
      }
    }
  }

  Future<void> _onUpdateNote(
    UpdateNoteEvent event,
    Emitter<SecureNotesState> emit,
  ) async {
    try {
      await updateNote(event.note);

      emit(const NoteOperationSuccess('Note updated successfully'));

      // Reload to show updated list
      final updatedNotes = await getAllNotes();
      if (state is SecureNotesLoaded) {
        final currentState = state as SecureNotesLoaded;
        emit(
          SecureNotesLoaded(
            notes: updatedNotes,
            searchQuery: currentState.searchQuery,
            filterCategory: currentState.filterCategory,
          ),
        );
      } else {
        emit(SecureNotesLoaded(notes: updatedNotes));
      }
    } catch (e) {
      final errorMessage = ErrorHandler.getUserMessage(e);
      if (state is SecureNotesLoaded) {
        final currentState = state as SecureNotesLoaded;
        emit(
          SecureNotesOperationFailure(
            notes: currentState.notes,
            errorMessage: errorMessage,
            searchQuery: currentState.searchQuery,
            filterCategory: currentState.filterCategory,
          ),
        );
      } else {
        emit(SecureNotesError(errorMessage));
      }
    }
  }

  Future<void> _onDeleteNote(
    DeleteNoteEvent event,
    Emitter<SecureNotesState> emit,
  ) async {
    try {
      await deleteNote(event.noteId);

      emit(const NoteOperationSuccess('Note deleted successfully'));

      // Reload to show updated list
      final updatedNotes = await getAllNotes();
      if (state is SecureNotesLoaded) {
        final currentState = state as SecureNotesLoaded;
        emit(
          SecureNotesLoaded(
            notes: updatedNotes,
            searchQuery: currentState.searchQuery,
            filterCategory: currentState.filterCategory,
          ),
        );
      } else {
        emit(SecureNotesLoaded(notes: updatedNotes));
      }
    } catch (e) {
      final errorMessage = ErrorHandler.getUserMessage(e);
      if (state is SecureNotesLoaded) {
        final currentState = state as SecureNotesLoaded;
        emit(
          SecureNotesOperationFailure(
            notes: currentState.notes,
            errorMessage: errorMessage,
            searchQuery: currentState.searchQuery,
            filterCategory: currentState.filterCategory,
          ),
        );
      } else {
        emit(SecureNotesError(errorMessage));
      }
    }
  }

  Future<void> _onSearchNotes(
    SearchNotesEvent event,
    Emitter<SecureNotesState> emit,
  ) async {
    if (state is SecureNotesLoaded) {
      final currentState = state as SecureNotesLoaded;
      emit(currentState.copyWith(searchQuery: event.query));
    }
  }

  Future<void> _onClearSearch(
    ClearSearchEvent event,
    Emitter<SecureNotesState> emit,
  ) async {
    if (state is SecureNotesLoaded) {
      final currentState = state as SecureNotesLoaded;
      emit(currentState.copyWith(clearSearch: true));
    }
  }

  Future<void> _onFilterByCategory(
    FilterNotesByCategoryEvent event,
    Emitter<SecureNotesState> emit,
  ) async {
    if (state is SecureNotesLoaded) {
      final currentState = state as SecureNotesLoaded;
      emit(currentState.copyWith(filterCategory: event.category));
    }
  }

  Future<void> _onClearCategoryFilter(
    ClearCategoryFilterEvent event,
    Emitter<SecureNotesState> emit,
  ) async {
    if (state is SecureNotesLoaded) {
      final currentState = state as SecureNotesLoaded;
      emit(currentState.copyWith(clearFilter: true));
    }
  }
}
