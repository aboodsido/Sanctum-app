import '../../../../core/error/exceptions.dart';
import '../../domain/entities/secure_note.dart';
import '../../domain/repositories/secure_notes_repository.dart';
import '../datasources/secure_notes_local_datasource.dart';
import '../models/secure_note_model.dart';

/// Implementation of SecureNotesRepository
class SecureNotesRepositoryImpl implements SecureNotesRepository {
  final SecureNotesLocalDataSource localDataSource;

  SecureNotesRepositoryImpl(this.localDataSource);

  @override
  Future<List<SecureNote>> getAllNotes() async {
    try {
      final noteModels = await localDataSource.getAllNotes();
      return noteModels.map((model) => model.toEntity()).toList();
    } on StorageException {
      rethrow;
    } on DataParsingException {
      rethrow;
    } catch (e) {
      throw UnknownException(
        message: 'Failed to get all notes',
        originalError: e,
      );
    }
  }

  @override
  Future<SecureNote?> getNoteById(String id) async {
    try {
      final noteModel = await localDataSource.getNoteById(id);
      return noteModel?.toEntity();
    } on NoteNotFoundException {
      return null;
    } on StorageException {
      rethrow;
    } catch (e) {
      throw UnknownException(message: 'Failed to get note', originalError: e);
    }
  }

  @override
  Future<void> createNote(SecureNote note) async {
    try {
      // Validate note
      if (note.title.trim().isEmpty) {
        throw ValidationException(
          message: 'Note title cannot be empty',
          code: 'VALIDATION_ERROR',
        );
      }

      final noteModel = SecureNoteModel.fromEntity(note);
      await localDataSource.createNote(noteModel);
    } on ValidationException {
      rethrow;
    } on StorageException {
      rethrow;
    } catch (e) {
      throw UnknownException(
        message: 'Failed to create note',
        originalError: e,
      );
    }
  }

  @override
  Future<void> updateNote(SecureNote note) async {
    try {
      // Validate note
      if (note.title.trim().isEmpty) {
        throw ValidationException(
          message: 'Note title cannot be empty',
          code: 'VALIDATION_ERROR',
        );
      }

      final noteModel = SecureNoteModel.fromEntity(note);
      await localDataSource.updateNote(noteModel);
    } on ValidationException {
      rethrow;
    } on NoteNotFoundException {
      rethrow;
    } on StorageException {
      rethrow;
    } catch (e) {
      throw UnknownException(
        message: 'Failed to update note',
        originalError: e,
      );
    }
  }

  @override
  Future<void> deleteNote(String id) async {
    try {
      await localDataSource.deleteNote(id);
    } on NoteNotFoundException {
      rethrow;
    } on StorageException {
      rethrow;
    } catch (e) {
      throw UnknownException(
        message: 'Failed to delete note',
        originalError: e,
      );
    }
  }

  @override
  Future<List<SecureNote>> searchNotes(String query) async {
    try {
      final allNotes = await getAllNotes();
      final lowercaseQuery = query.toLowerCase();
      return allNotes.where((note) {
        return note.title.toLowerCase().contains(lowercaseQuery) ||
            note.content.toLowerCase().contains(lowercaseQuery);
      }).toList();
    } catch (e) {
      if (e is AppException) rethrow;

      throw UnknownException(
        message: 'Failed to search notes',
        originalError: e,
      );
    }
  }

  @override
  Future<List<SecureNote>> getNotesByCategory(NoteCategory category) async {
    try {
      final allNotes = await getAllNotes();
      return allNotes.where((note) => note.category == category).toList();
    } catch (e) {
      if (e is AppException) rethrow;

      throw UnknownException(
        message: 'Failed to get notes by category',
        originalError: e,
      );
    }
  }
}
