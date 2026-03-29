// lib/presentation/pages/day/day_detail_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/diary_entry_model.dart';
import '../../../data/repositories/diary_repository.dart';
import '../../widgets/timeline/entry_card.dart';
import '../../widgets/common/empty_state_widget.dart';

final _dayEntriesProvider = StreamProvider.family<List<DiaryEntryModel>, String>((ref, dayKey) {
  final repo = ref.watch(diaryRepositoryProvider);
  return repo.watchEntriesForDay(dayKey);
});

class DayDetailPage extends ConsumerWidget {
  final String dayKey;

  const DayDetailPage({super.key, required this.dayKey});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entriesAsync = ref.watch(_dayEntriesProvider(dayKey));
    final date = DiaryDateUtils.parseDay(dayKey);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(DiaryDateUtils.formatDayHeader(date)),
            Text(
              '$dayKey',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.map_outlined),
            tooltip: 'Veure ruta',
            onPressed: () => context.push('/map/$dayKey'),
          ),
        ],
      ),
      body: entriesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (entries) {
          if (entries.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.calendar_today_outlined,
              title: 'Cap entrada per aquest dia',
              message: 'Afegeix una nota o fotografia per a aquest dia.',
              actionLabel: 'Escriure nota',
              onAction: () => context.push('${AppRoutes.createNote}?dayKey=$dayKey'),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: EntryCard(
                  entry: entry,
                  onDelete: () => _deleteEntry(context, ref, entry),
                  onEdit: entry.isNote
                      ? () => context.push('/note/edit/${entry.id}')
                      : null,
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEntrySheet(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddEntrySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Escriure nota'),
              onTap: () {
                Navigator.pop(context);
                context.push('${AppRoutes.createNote}?dayKey=$dayKey');
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Afegir fotografia'),
              onTap: () {
                Navigator.pop(context);
                context.push('${AppRoutes.photo}?dayKey=$dayKey');
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteEntry(BuildContext context, WidgetRef ref, DiaryEntryModel entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar entrada'),
        content: const Text('Segur que vols eliminar aquesta entrada? Aquesta acció no es pot desfer.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel·lar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    final repo = ref.read(diaryRepositoryProvider);
    await repo.deleteEntry(entry.id, entry.dayKey);
  }
}
