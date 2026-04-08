import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:uuid/uuid.dart';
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
  bool _didPopulateFields = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error: User not authenticated')),
        );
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
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: $e')));
          setState(() => _isSaving = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final existingNote = ref.watch(noteByIdProvider(widget.noteId));
    if (!_didPopulateFields && existingNote != null) {
      _existingNote = existingNote;
      _titleController.text = existingNote.title;
      _bodyController.text = existingNote.body;
      _didPopulateFields = true;
    }

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: _ToolbarButton(
            icon: LucideIcons.chevronLeft,
            onPressed: () => context.pop(),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              existingNote == null ? 'New note' : 'Edit note',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 2),
            Text(
              existingNote == null
                  ? 'Capture your thought'
                  : 'Update your note',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: _isSaving
                ? const Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Color(0xFF171717),
                        strokeWidth: 2.2,
                      ),
                    ),
                  )
                : _ToolbarButton(icon: LucideIcons.check, onPressed: _saveNote),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFCF7),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: const Color(0xFFE4DDD2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Title',
                  style: theme.textTheme.bodySmall?.copyWith(
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _titleController,
                  style: theme.textTheme.headlineMedium,
                  decoration: const InputDecoration(
                    hintText: 'Give your note a title',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 18),
                  child: Divider(height: 1),
                ),
                Text(
                  'Content',
                  style: theme.textTheme.bodySmall?.copyWith(
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: TextField(
                    controller: _bodyController,
                    maxLines: null,
                    expands: true,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: const Color(0xFF171717),
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Start writing...',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ToolbarButton extends StatelessWidget {
  const _ToolbarButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFFFCF7),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE4DDD2)),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, size: 18, color: const Color(0xFF171717)),
        ),
      ),
    );
  }
}
