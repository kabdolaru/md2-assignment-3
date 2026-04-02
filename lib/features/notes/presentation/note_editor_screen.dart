import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../domain/note_model.dart';
import 'notes_providers.dart';
import '../../auth/presentation/auth_providers.dart';

class NoteEditorScreen extends ConsumerStatefulWidget {
  final String? noteId;

  const NoteEditorScreen({super.key, this.noteId});

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  Note? _existingNote;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.noteId != null) {
      final notes = ref.read(notesProvider).value ?? [];
      try {
        _existingNote = notes.firstWhere((n) => n.id == widget.noteId);
        _titleController.text = _existingNote!.title;
        _bodyController.text = _existingNote!.body;
      } catch (_) {}
    }
  }

  Future<void> _saveNote() async {
    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();
    
    if (title.isEmpty && body.isEmpty) {
      context.pop();
      return;
    }

    setState(() => _isSaving = true);
    final uid = ref.read(authRepositoryProvider).currentUserUid;
    if (uid == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error: User not authenticated')));
        setState(() => _isSaving = false);
      }
      return;
    }

    final repo = ref.read(notesRepositoryProvider);
    final now = DateTime.now();

    try {
      final Future<void> saveFuture;
      if (_existingNote != null) {
        final updated = _existingNote!.copyWith(
          title: title,
          body: body,
          updatedAt: now,
        );
        saveFuture = repo.updateNote(uid, updated);
      } else {
        final newNote = Note(
          id: const Uuid().v4(),
          title: title,
          body: body,
          createdAt: now,
          updatedAt: now,
        );
        saveFuture = repo.addNote(uid, newNote);
      }

      await saveFuture.timeout(const Duration(seconds: 5));
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        if (e is TimeoutException) {
          context.pop();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
          setState(() => _isSaving = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(LucideIcons.chevronLeft),
          onPressed: () => context.pop(),
        ),
        title: Text(_existingNote == null ? 'New Note' : 'Edit Note'),
        actions: [
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20, height: 20,
                child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2),
              ),
            )
          else
            IconButton(
              icon: Icon(LucideIcons.check),
              onPressed: _saveNote,
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
              decoration: const InputDecoration(
                hintText: 'Title',
                border: InputBorder.none,
                focusedBorder: InputBorder.none,
                enabledBorder: InputBorder.none,
                fillColor: Colors.transparent,
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const SizedBox(height: 8),
            const Divider(color: Colors.black12, height: 1),
            const SizedBox(height: 16),
            Expanded(
              child: TextField(
                controller: _bodyController,
                maxLines: null,
                expands: true,
                style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87),
                decoration: const InputDecoration(
                  hintText: 'Start writing...',
                  border: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  fillColor: Colors.transparent,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
