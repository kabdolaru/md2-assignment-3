import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/note_model.dart';
import '../domain/notes_repository.dart';

class FirebaseNotesRepository implements NotesRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Stream<List<Note>> watchNotes(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('notes')
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Note.fromMap(doc.id, doc.data()))
            .toList());
  }

  @override
  Future<void> addNote(String uid, Note note) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('notes')
        .doc(note.id)
        .set(note.toMap());
  }

  @override
  Future<void> updateNote(String uid, Note note) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('notes')
        .doc(note.id)
        .update(note.toMap());
  }

  @override
  Future<void> deleteNote(String uid, String noteId) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('notes')
        .doc(noteId)
        .delete();
  }
}
