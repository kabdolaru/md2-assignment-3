import '../domain/note_model.dart';

abstract class NotesRepository {
  Stream<List<Note>> watchNotes(String uid);
  Future<void> addNote(String uid, Note note);
  Future<void> updateNote(String uid, Note note);
  Future<void> deleteNote(String uid, String noteId);
}
