// lib/presentation/widgets/timeline/day_card.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/date_utils.dart';
import '../../../data/models/diary_day_model.dart';

class DayCard extends StatelessWidget {
  final DiaryDayModel day;
  const DayCard({super.key, required this.day});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isToday = DiaryDateUtils.dayKey(DateTime.now()) == day.dayKey;

    return Card(
      child: InkWell(
        onTap: () => context.push('/day/${day.dayKey}'),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Indicador de dia
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isToday
                          ? theme.colorScheme.primary
                          : theme.colorScheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      DiaryDateUtils.formatDayHeader(day.date),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: isToday ? Colors.white : theme.colorScheme.primary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  if (isToday) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text('Avui', style: TextStyle(color: Colors.white, fontSize: 11)),
                    ),
                  ],
                  const Spacer(),
                  const Icon(Icons.chevron_right, size: 20),
                ],
              ),
              const SizedBox(height: 12),

              // Estadístiques del dia
              Row(
                children: [
                  if (day.entryCount > 0)
                    _StatBadge(
                      icon: Icons.edit_outlined,
                      count: day.entryCount - day.photoCount,
                      label: 'notes',
                      color: const Color(0xFF457B9D),
                    ),
                  if (day.photoCount > 0) ...[
                    const SizedBox(width: 8),
                    _StatBadge(
                      icon: Icons.photo_outlined,
                      count: day.photoCount,
                      label: 'fotos',
                      color: const Color(0xFFE76F51),
                    ),
                  ],
                  if (day.gpsPointCount > 0) ...[
                    const SizedBox(width: 8),
                    _StatBadge(
                      icon: Icons.location_on_outlined,
                      count: day.gpsPointCount,
                      label: 'GPS',
                      color: const Color(0xFF2D6A4F),
                    ),
                  ],
                  if (day.entryCount == 0 && day.gpsPointCount == 0)
                    Text(
                      'Sense entrades',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.4),
                      ),
                    ),
                ],
              ),

              // Summary si n'hi ha
              if (day.summary != null) ...[
                const SizedBox(height: 8),
                Text(
                  day.summary!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final IconData icon;
  final int count;
  final String label;
  final Color color;

  const _StatBadge({
    required this.icon,
    required this.count,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            '$count $label',
            style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
