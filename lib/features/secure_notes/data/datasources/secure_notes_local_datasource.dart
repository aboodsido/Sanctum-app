import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/error/exceptions.dart';
import '../models/secure_note_model.dart';

/// Local data source for secure notes using encrypted storage
class SecureNotesLocalDataSource {
  final FlutterSecureStorage secureStorage;
  static const String _notesKey = 'secure_notes';

  SecureNotesLocalDataSource(this.secureStorage);

  /// Get all notes from secure storage
  Future<List<SecureNoteModel>> getAllNotes() async {
    try {
      final notesJson = await secureStorage.read(key: _notesKey);
      if (notesJson == null || notesJson.isEmpty) {
        return [];
      }

      try {
        return SecureNoteModel.decodeList(notesJson);
      } catch (e) {
        throw DataParsingException(
          message: 'Failed to parse notes data',
          code: 'DATA_PARSING_ERROR',
          originalError: e,
        );
      }
    } catch (e) {
      if (e is DataParsingException) rethrow;

      throw StorageException(
        message: 'Failed to load notes from storage',
        code: 'STORAGE_READ_ERROR',
        originalError: e,
      );
    }
  }

  /// Save all notes to secure storage
  Future<void> saveNotes(List<SecureNoteModel> notes) async {
    try {
      final notesJson = SecureNoteModel.encodeList(notes);
      await secureStorage.write(key: _notesKey, value: notesJson);
    } catch (e) {
      throw StorageException(
        message: 'Failed to save notes to storage',
        code: 'STORAGE_WRITE_ERROR',
        originalError: e,
      );
    }
  }

  /// Get a specific note by ID
  Future<SecureNoteModel?> getNoteById(String id) async {
    try {
      final notes = await getAllNotes();
      try {
        return notes.firstWhere((note) => note.id == id);
      } catch (e) {
        throw NoteNotFoundException(
          message: 'Note with ID $id not found',
          code: 'NOTE_NOT_FOUND',
        );
      }
    } catch (e) {
      if (e is NoteNotFoundException) rethrow;

      throw StorageException(
        message: 'Failed to retrieve note',
        code: 'STORAGE_READ_ERROR',
        originalError: e,
      );
    }
  }

  /// Create a new note
  Future<void> createNote(SecureNoteModel note) async {
    try {
      final notes = await getAllNotes();
      notes.add(note);
      await saveNotes(notes);
    } catch (e) {
      if (e is StorageException) rethrow;

      throw StorageException(
        message: 'Failed to create note',
        code: 'STORAGE_WRITE_ERROR',
        originalError: e,
      );
    }
  }

  /// Update an existing note
  Future<void> updateNote(SecureNoteModel note) async {
    try {
      final notes = await getAllNotes();
      final index = notes.indexWhere((n) => n.id == note.id);

      if (index == -1) {
        throw NoteNotFoundException(
          message: 'Cannot update: Note not found',
          code: 'NOTE_NOT_FOUND',
        );
      }

      notes[index] = note;
      await saveNotes(notes);
    } catch (e) {
      if (e is NoteNotFoundException || e is StorageException) rethrow;

      throw StorageException(
        message: 'Failed to update note',
        code: 'STORAGE_WRITE_ERROR',
        originalError: e,
      );
    }
  }

  /// Delete a note
  Future<void> deleteNote(String id) async {
    try {
      final notes = await getAllNotes();
      final initialLength = notes.length;
      notes.removeWhere((note) => note.id == id);

      if (notes.length == initialLength) {
        throw NoteNotFoundException(
          message: 'Cannot delete: Note not found',
          code: 'NOTE_NOT_FOUND',
        );
      }

      await saveNotes(notes);
    } catch (e) {
      if (e is NoteNotFoundException || e is StorageException) rethrow;

      throw StorageException(
        message: 'Failed to delete note',
        code: 'STORAGE_DELETE_ERROR',
        originalError: e,
      );
    }
  }

  /// Clear all notes (for testing or reset)
  Future<void> clearAllNotes() async {
    try {
      await secureStorage.delete(key: _notesKey);
    } catch (e) {
      throw StorageException(
        message: 'Failed to clear all notes',
        code: 'STORAGE_DELETE_ERROR',
        originalError: e,
      );
    }
  }
}
