import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'notes_providers.dart';
import 'pdf_export_service.dart';
import '../../auth/presentation/auth_providers.dart';
import '../domain/note_model.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notesAsync = ref.watch(notesProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('My notes'),
        actions: [
          IconButton(
            icon: Icon(LucideIcons.fileText),
            onPressed: () async {
              final notesOpt = ref.read(notesProvider).value;
              if (notesOpt != null && notesOpt.isNotEmpty) {
                await PdfExportService.exportNotesToPdf(notesOpt);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('No notes to export')),
                );
              }
            },
            tooltip: 'Export to PDF',
          ),
          IconButton(
            icon: Icon(LucideIcons.user),
            onPressed: () => context.push('/home/profile'),
            tooltip: 'Profile',
          ),
          const SizedBox(width: 8), // Together with icon button's default padding, this adds roughly 16px to the edge
        ],
      ),
      body: notesAsync.when(
        loading: () => Consumer(
          builder: (context, ref, child) {
            return FutureBuilder(
              future: Future.delayed(const Duration(seconds: 3)),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  return _buildEmptyState();
                }
                return const Center(child: CircularProgressIndicator(color: Colors.black));
              },
            );
          },
        ),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (notes) {
          final filteredNotes = notes.where((n) {
            return n.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                   n.body.toLowerCase().contains(_searchQuery.toLowerCase());
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'Search notes...',
                    prefixIcon: Icon(LucideIcons.search, size: 20, color: Colors.black54),
                    suffixIcon: _searchQuery.isNotEmpty 
                      ? IconButton(
                          icon: Icon(LucideIcons.x, size: 18), 
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          }
                        ) 
                      : null,
                  ),
                ),
              ),
              if (filteredNotes.isEmpty && _searchQuery.isNotEmpty)
                const Expanded(child: Center(child: Text('No matching notes found')))
              else if (notes.isEmpty)
                Expanded(child: _buildEmptyState())
              else
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                    itemCount: filteredNotes.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final note = filteredNotes[index];
                      return _NoteCard(note: note);
                    },
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        onPressed: () => context.push('/home/editor'),
        icon: Icon(LucideIcons.plus),
        label: const Text('Add Note'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(child: Text('No notes yet. Tap Add Note to create one.'));
  }
}

class _NoteCard extends ConsumerWidget {
  final Note note;
  const _NoteCard({required this.note});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateStr = '${note.updatedAt.day} ${_getMonthName(note.updatedAt.month)}, ${note.updatedAt.year}';
    final timeStr = '${note.updatedAt.hour.toString().padLeft(2, '0')}:${note.updatedAt.minute.toString().padLeft(2, '0')}';

    return Dismissible(
      key: Key(note.id),
      direction: DismissDirection.endToStart,
      background: Container(
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: Icon(LucideIcons.trash2, color: Colors.red),
      ),
      onDismissed: (_) {
        final uid = ref.read(authRepositoryProvider).currentUserUid;
        if (uid != null) {
          ref.read(notesRepositoryProvider).deleteNote(uid, note.id);
        }
      },
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => context.push('/home/editor?id=${note.id}'),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(LucideIcons.stickyNote, size: 20, color: Colors.black87),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        note.title.isEmpty ? 'Untitled' : note.title,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$dateStr  •  $timeStr',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(LucideIcons.trash2, size: 20, color: Colors.black45),
                  onPressed: () {
                    final uid = ref.read(authRepositoryProvider).currentUserUid;
                    if (uid != null) {
                      ref.read(notesRepositoryProvider).deleteNote(uid, note.id);
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getMonthName(int month) {
    const months = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];
    return months[month - 1];
  }
}
