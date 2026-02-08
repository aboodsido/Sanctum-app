import '../entities/secure_note.dart';
import '../repositories/secure_notes_repository.dart';

class GetAllNotes {
  final SecureNotesRepository repository;

  GetAllNotes(this.repository);

  Future<List<SecureNote>> call() async {
    return await repository.getAllNotes();
  }
}

class CreateNote {
  final SecureNotesRepository repository;

  CreateNote(this.repository);

  Future<void> call(SecureNote note) async {
    return await repository.createNote(note);
  }
}

class UpdateNote {
  final SecureNotesRepository repository;

  UpdateNote(this.repository);

  Future<void> call(SecureNote note) async {
    return await repository.updateNote(note);
  }
}

class DeleteNote {
  final SecureNotesRepository repository;

  DeleteNote(this.repository);

  Future<void> call(String id) async {
    return await repository.deleteNote(id);
  }
}

class SearchNotes {
  final SecureNotesRepository repository;

  SearchNotes(this.repository);

  Future<List<SecureNote>> call(String query) async {
    return await repository.searchNotes(query);
  }
}

class GetNotesByCategory {
  final SecureNotesRepository repository;

  GetNotesByCategory(this.repository);

  Future<List<SecureNote>> call(NoteCategory category) async {
    return await repository.getNotesByCategory(category);
  }
}
