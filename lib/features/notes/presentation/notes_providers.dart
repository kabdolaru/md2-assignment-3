import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/presentation/auth_providers.dart';
import '../domain/note_model.dart';
import '../domain/notes_repository.dart';
import '../data/notes_repository_firebase.dart';
import '../data/notes_repository_mock.dart';

final mockNotesRepositoryProvider = Provider<MockNotesRepository>(
  (ref) => MockNotesRepository(),
);

final notesRepositoryProvider = Provider<NotesRepository>((ref) {
  final isFirebaseInitialized = ref.read(firebaseInitializedProvider);
  if (isFirebaseInitialized) {
    return FirebaseNotesRepository(
      authRepository: ref.read(authRepositoryProvider),
    );
  }
  return ref.read(mockNotesRepositoryProvider);
});

final notesProvider = StreamProvider<List<Note>>((ref) {
  final uid = ref.watch(authStateProvider).value;
  if (uid == null) {
    return Stream.value([]);
  }
  return ref.watch(notesRepositoryProvider).watchNotes(uid);
});

final noteByIdProvider = Provider.family<Note?, String?>((ref, noteId) {
  if (noteId == null) {
    return null;
  }

  final notes = ref.watch(notesProvider).value ?? const <Note>[];
  for (final note in notes) {
    if (note.id == noteId) {
      return note;
    }
  }
  return null;
});
