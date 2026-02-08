import 'package:equatable/equatable.dart';

import '../../domain/entities/secure_note.dart';

/// Base class for all SecureNotes states
abstract class SecureNotesState extends Equatable {
  const SecureNotesState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class SecureNotesInitial extends SecureNotesState {}

/// Loading state
class SecureNotesLoading extends SecureNotesState {}

/// Loaded state with notes
class SecureNotesLoaded extends SecureNotesState {
  final List<SecureNote> notes;
  final String? searchQuery;
  final NoteCategory? filterCategory;

  const SecureNotesLoaded({
    required this.notes,
    this.searchQuery,
    this.filterCategory,
  });

  List<SecureNote> get filteredNotes {
    var result = notes;

    // Apply category filter
    if (filterCategory != null) {
      result = result.where((note) => note.category == filterCategory).toList();
    }

    // Apply search filter
    if (searchQuery != null && searchQuery!.isNotEmpty) {
      final query = searchQuery!.toLowerCase();
      result = result.where((note) {
        return note.title.toLowerCase().contains(query) ||
            note.content.toLowerCase().contains(query);
      }).toList();
    }

    // Sort by updated date (newest first)
    result.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    return result;
  }

  SecureNotesLoaded copyWith({
    List<SecureNote>? notes,
    String? searchQuery,
    NoteCategory? filterCategory,
    bool clearSearch = false,
    bool clearFilter = false,
  }) {
    return SecureNotesLoaded(
      notes: notes ?? this.notes,
      searchQuery: clearSearch ? null : (searchQuery ?? this.searchQuery),
      filterCategory: clearFilter
          ? null
          : (filterCategory ?? this.filterCategory),
    );
  }

  @override
  List<Object?> get props => [notes, searchQuery, filterCategory];
}

/// Error state
class SecureNotesError extends SecureNotesState {
  final String message;

  const SecureNotesError(this.message);

  @override
  List<Object?> get props => [message];
}

/// Note operation success state
class NoteOperationSuccess extends SecureNotesState {
  final String message;

  const NoteOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

/// Note operation failure state (keeps the data visible)
class SecureNotesOperationFailure extends SecureNotesLoaded {
  final String errorMessage;

  const SecureNotesOperationFailure({
    required super.notes,
    required this.errorMessage,
    super.searchQuery,
    super.filterCategory,
  });

  @override
  List<Object?> get props => [...super.props, errorMessage];
}
