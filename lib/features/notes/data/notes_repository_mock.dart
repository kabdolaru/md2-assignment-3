import 'dart:async';
import '../domain/note_model.dart';
import '../domain/notes_repository.dart';

class MockNotesRepository implements NotesRepository {
  final Map<String, List<Note>> _notesData = {};
  final _controller = StreamController<Map<String, List<Note>>>.broadcast();

  MockNotesRepository() {
    _controller.stream.listen((event) {});
  }

  @override
  Stream<List<Note>> watchNotes(String uid) {
    // Return a stream that starts with current data and then listens for changes
    final controller = StreamController<List<Note>>();
    
    void pushData() {
      final list = List<Note>.from(_notesData[uid] ?? []);
      list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      if (!controller.isClosed) controller.add(list);
    }

    pushData();
    final subscription = _controller.stream.listen((_) => pushData());
    
    controller.onCancel = () {
      subscription.cancel();
      controller.close();
    };

    return controller.stream;
  }

  @override
  Future<void> addNote(String uid, Note note) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final userNotes = _notesData[uid] ?? [];
    userNotes.add(note);
    _notesData[uid] = userNotes;
    _controller.add(_notesData);
  }

  @override
  Future<void> updateNote(String uid, Note note) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final userNotes = _notesData[uid] ?? [];
    final index = userNotes.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      userNotes[index] = note;
      _notesData[uid] = userNotes;
      _controller.add(_notesData);
    }
  }

  @override
  Future<void> deleteNote(String uid, String noteId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final userNotes = _notesData[uid] ?? [];
    userNotes.removeWhere((n) => n.id == noteId);
    _notesData[uid] = userNotes;
    _controller.add(_notesData);
  }
}
