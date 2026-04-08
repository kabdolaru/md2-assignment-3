import 'package:cloud_firestore/cloud_firestore.dart';
import '../../auth/domain/auth_repository.dart';
import '../domain/note_model.dart';
import '../domain/notes_repository.dart';

class FirebaseNotesRepository implements NotesRepository {
  FirebaseNotesRepository({
    required AuthRepository authRepository,
    FirebaseFirestore? firestore,
  }) : _authRepository = authRepository,
       _firestore = firestore ?? FirebaseFirestore.instance;

  final AuthRepository _authRepository;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _notesCollection(String uid) {
    return _firestore.collection('users').doc(uid).collection('notes');
  }

  Future<void> _refreshToken() async {
    await _authRepository.getJwtToken(forceRefresh: true);
  }

  @override
  Stream<List<Note>> watchNotes(String uid) async* {
    await _refreshToken();
    yield* _notesCollection(uid)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Note.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  @override
  Future<void> addNote(String uid, Note note) async {
    await _refreshToken();
    await _notesCollection(uid).doc(note.id).set(note.toMap());
  }

  @override
  Future<void> updateNote(String uid, Note note) async {
    await _refreshToken();
    await _notesCollection(uid).doc(note.id).update(note.toMap());
  }

  @override
  Future<void> deleteNote(String uid, String noteId) async {
    await _refreshToken();
    await _notesCollection(uid).doc(noteId).delete();
  }
}
