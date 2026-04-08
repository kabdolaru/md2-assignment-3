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
    final theme = Theme.of(context);
    final notesAsync = ref.watch(notesProvider);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 78,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('My notes', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(
              'Capture ideas and keep them close.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          _ActionBubble(
            icon: LucideIcons.fileText,
            tooltip: 'Export to PDF',
            onTap: () async {
              final notesOpt = ref.read(notesProvider).value;
              if (notesOpt != null && notesOpt.isNotEmpty) {
                await PdfExportService.exportNotesToPdf(notesOpt);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('No notes to export')),
                );
              }
            },
          ),
          const SizedBox(width: 8),
          _ActionBubble(
            icon: LucideIcons.user,
            tooltip: 'Profile',
            onTap: () => context.push('/home/profile'),
          ),
          const SizedBox(width: 20),
        ],
      ),
      body: notesAsync.when(
        loading: () => Consumer(
          builder: (context, ref, child) {
            return FutureBuilder(
              future: Future.delayed(const Duration(seconds: 3)),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  return _buildEmptyState(context);
                }
                return const Center(
                  child: CircularProgressIndicator(color: Color(0xFF171717)),
                );
              },
            );
          },
        ),
        error: (err, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Error: $err',
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ),
        ),
        data: (notes) {
          final filteredNotes = notes.where((n) {
            return n.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                n.body.toLowerCase().contains(_searchQuery.toLowerCase());
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFE8DE),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: 'Search notes',
                      prefixIcon: const Icon(LucideIcons.search, size: 18),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(LucideIcons.x, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 16,
                      ),
                    ),
                  ),
                ),
              ),
              if (filteredNotes.isEmpty && _searchQuery.isNotEmpty)
                Expanded(
                  child: _buildMessageState(
                    context,
                    icon: LucideIcons.searchX,
                    title: 'Nothing found',
                    subtitle: 'Try a different keyword or clear your search.',
                  ),
                )
              else if (notes.isEmpty)
                Expanded(child: _buildEmptyState(context))
              else
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
                    itemCount: filteredNotes.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 14),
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
        onPressed: () => context.push('/home/editor'),
        icon: const Icon(LucideIcons.plus),
        label: const Text('Add Note'),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return _buildMessageState(
      context,
      icon: LucideIcons.stickyNote,
      title: 'No notes yet',
      subtitle:
          'Tap Add Note to create your first note and start building your space.',
    );
  }

  Widget _buildMessageState(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFCF7),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: const Color(0xFFE4DDD2)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1EBE2),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Icon(icon, color: const Color(0xFF171717), size: 28),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: theme.textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionBubble extends StatelessWidget {
  const _ActionBubble({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: const Color(0xFFFFFCF7),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE4DDD2)),
          ),
          child: Icon(icon, size: 18, color: const Color(0xFF171717)),
        ),
      ),
    );
  }
}

class _NoteCard extends ConsumerWidget {
  const _NoteCard({required this.note});

  final Note note;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final dateStr =
        '${note.updatedAt.day} ${_getMonthName(note.updatedAt.month)}, ${note.updatedAt.year}';
    final timeStr =
        '${note.updatedAt.hour.toString().padLeft(2, '0')}:${note.updatedAt.minute.toString().padLeft(2, '0')}';

    return Dismissible(
      key: Key(note.id),
      direction: DismissDirection.endToStart,
      background: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF8D9D5),
          borderRadius: BorderRadius.circular(28),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(LucideIcons.trash2, color: Color(0xFF7A1B15)),
      ),
      onDismissed: (_) {
        final uid = ref.read(authRepositoryProvider).currentUserUid;
        if (uid != null) {
          ref.read(notesRepositoryProvider).deleteNote(uid, note.id);
        }
      },
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: () => context.push('/home/editor?id=${note.id}'),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 10, 18),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1EBE2),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    LucideIcons.stickyNote,
                    size: 20,
                    color: Color(0xFF171717),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        note.title.isEmpty ? 'Untitled' : note.title,
                        style: theme.textTheme.titleLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        note.body.isEmpty ? 'No additional text' : note.body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF5D5750),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '$dateStr  •  $timeStr',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    LucideIcons.trash2,
                    size: 18,
                    color: Color(0xFF7A7368),
                  ),
                  onPressed: () {
                    final uid = ref.read(authRepositoryProvider).currentUserUid;
                    if (uid != null) {
                      ref
                          .read(notesRepositoryProvider)
                          .deleteNote(uid, note.id);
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
    const months = [
      'jan',
      'feb',
      'mar',
      'apr',
      'may',
      'jun',
      'jul',
      'aug',
      'sep',
      'oct',
      'nov',
      'dec',
    ];
    return months[month - 1];
  }
}
