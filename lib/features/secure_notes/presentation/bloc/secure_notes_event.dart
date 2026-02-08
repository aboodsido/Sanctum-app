import 'package:equatable/equatable.dart';

import '../../domain/entities/secure_note.dart';

/// Base class for all SecureNotes events
abstract class SecureNotesEvent extends Equatable {
  const SecureNotesEvent();

  @override
  List<Object?> get props => [];
}

/// Load all notes
class LoadNotes extends SecureNotesEvent {}

/// Create a new note
class CreateNoteEvent extends SecureNotesEvent {
  final SecureNote note;

  const CreateNoteEvent(this.note);

  @override
  List<Object?> get props => [note];
}

/// Update an existing note
class UpdateNoteEvent extends SecureNotesEvent {
  final SecureNote note;

  const UpdateNoteEvent(this.note);

  @override
  List<Object?> get props => [note];
}

/// Delete a note
class DeleteNoteEvent extends SecureNotesEvent {
  final String noteId;

  const DeleteNoteEvent(this.noteId);

  @override
  List<Object?> get props => [noteId];
}

/// Search notes
class SearchNotesEvent extends SecureNotesEvent {
  final String query;

  const SearchNotesEvent(this.query);

  @override
  List<Object?> get props => [query];
}

/// Clear search
class ClearSearchEvent extends SecureNotesEvent {}

/// Filter notes by category
class FilterNotesByCategoryEvent extends SecureNotesEvent {
  final NoteCategory? category;

  const FilterNotesByCategoryEvent(this.category);

  @override
  List<Object?> get props => [category];
}

/// Clear category filter
class ClearCategoryFilterEvent extends SecureNotesEvent {}
