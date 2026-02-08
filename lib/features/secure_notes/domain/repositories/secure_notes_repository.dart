import '../entities/secure_note.dart';

/// Repository interface for secure notes operations
abstract class SecureNotesRepository {
  /// Get all secure notes
  Future<List<SecureNote>> getAllNotes();

  /// Get a specific note by ID
  Future<SecureNote?> getNoteById(String id);

  /// Create a new note
  Future<void> createNote(SecureNote note);

  /// Update an existing note
  Future<void> updateNote(SecureNote note);

  /// Delete a note
  Future<void> deleteNote(String id);

  /// Search notes by title or content
  Future<List<SecureNote>> searchNotes(String query);

  /// Get notes by category
  Future<List<SecureNote>> getNotesByCategory(NoteCategory category);
}
