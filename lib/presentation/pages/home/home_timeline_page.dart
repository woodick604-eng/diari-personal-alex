// lib/presentation/pages/home/home_timeline_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/router/app_router.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/diary_day_model.dart';
import '../../../data/repositories/diary_repository.dart';
import '../../widgets/timeline/day_card.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/error_state_widget.dart';

class HomeTimelinePage extends ConsumerWidget {
  const HomeTimelinePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final daysStream = ref.watch(daysStreamProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quadern de bitàcola'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Cercar',
            onPressed: () => context.push(AppRoutes.search),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Configuració',
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: daysStream.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => ErrorStateWidget(message: err.toString()),
        data: (days) {
          if (days.isEmpty) {
            return Column(
              children: [
                const _LatestLocationSection(),
                Expanded(
                  child: EmptyStateWidget(
                    icon: Icons.book_outlined,
                    title: 'El teu diari és buit',
                    message: 'Comença a escriure la teva primera entrada.',
                    actionLabel: 'Escriure nota',
                    onAction: () => context.push('${AppRoutes.createNote}?dayKey=${DiaryDateUtils.todayKey()}'),
                  ),
                ),
              ],
            );
          }
          return CustomScrollView(
            slivers: [
              // Fase 5: Última ubicació registrada
              const SliverToBoxAdapter(
                child: _LatestLocationSection(),
              ),
              _TimelineList(days: days),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEntrySheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Nova entrada'),
      ),
    );
  }

  void _showAddEntrySheet(BuildContext context) {
    final todayKey = DiaryDateUtils.todayKey();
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
                context.push('${AppRoutes.createNote}?dayKey=$todayKey');
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Afegir fotografia'),
              onTap: () {
                Navigator.pop(context);
                context.push('${AppRoutes.photo}?dayKey=$todayKey');
              },
            ),
          ],
        ),
      ),
    );
  }
}

// --- Widgets interns ---

class _LatestLocationSection extends ConsumerWidget {
  const _LatestLocationSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final lastPoint = ref.watch(lastGpsPointProvider);
    final settings = ref.watch(appSettingsProvider);

    if (!settings.gpsTrackingEnabled && lastPoint == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Card(
        color: theme.colorScheme.primaryContainer.withOpacity(0.2),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: theme.colorScheme.primary.withOpacity(0.1)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(
                settings.gpsTrackingEnabled ? Icons.gps_fixed : Icons.gps_off_outlined,
                size: 20,
                color: settings.gpsTrackingEnabled ? theme.colorScheme.primary : theme.colorScheme.onSurface.withOpacity(0.4),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      settings.gpsTrackingEnabled ? 'Seguiment actiu' : 'Seguiment pausat',
                      style: theme.textTheme.titleSmall?.copyWith(fontSize: 12),
                    ),
                    if (lastPoint != null)
                      Text(
                        'Última: ${lastPoint.latitude.toStringAsFixed(4)}, ${lastPoint.longitude.toStringAsFixed(4)} (${DateFormat.Hm().format(lastPoint.timestamp)})',
                        style: theme.textTheme.bodySmall,
                      )
                    else
                      Text('Sense dades d\'ubicació avui', style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              if (settings.gpsTrackingEnabled)
                const SizedBox(
                  width: 10,
                  height: 10,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimelineList extends StatelessWidget {
  final List<DiaryDayModel> days;
  const _TimelineList({required this.days});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // Capçalera del mes actual si el primer dia és d'aquest mes
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final day = days[index];
                final prevDay = index > 0 ? days[index - 1] : null;

                // Insereix capçalera de mes si és necessari
                final showMonthHeader = prevDay == null ||
                    prevDay.date.month != day.date.month ||
                    prevDay.date.year != day.date.year;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (showMonthHeader) _MonthHeader(date: day.date),
                    DayCard(day: day),
                    const SizedBox(height: 8),
                  ],
                );
              },
              childCount: days.length,
            ),
          ),
        ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
      ],
    );
  }
}

class _MonthHeader extends StatelessWidget {
  final DateTime date;
  const _MonthHeader({required this.date});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCurrentMonth = date.month == DateTime.now().month && date.year == DateTime.now().year;
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Row(
        children: [
          Text(
            DateFormat('MMMM yyyy', 'ca').format(date).toUpperCase(),
            style: theme.textTheme.labelLarge?.copyWith(
              color: isCurrentMonth
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface.withOpacity(0.5),
              letterSpacing: 1.5,
              fontSize: 11,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Divider(
            color: theme.colorScheme.onSurface.withOpacity(0.1),
          )),
        ],
      ),
    );
  }
}

// Provider del stream de dies
final daysStreamProvider = StreamProvider<List<DiaryDayModel>>((ref) {
  final repo = ref.watch(diaryRepositoryProvider);
  return repo.watchDays(limit: 90);
});
