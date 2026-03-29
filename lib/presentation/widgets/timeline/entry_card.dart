// lib/presentation/widgets/timeline/entry_card.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/diary_entry_model.dart';

class EntryCard extends StatelessWidget {
  final DiaryEntryModel entry;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;
  final bool showDay;

  const EntryCard({
    super.key,
    required this.entry,
    this.onDelete,
    this.onEdit,
    this.showDay = false,
  });

  @override
  Widget build(BuildContext context) {
    return switch (entry.type) {
      AppConstants.typeNote => _NoteCard(entry: entry, onDelete: onDelete, onEdit: onEdit, showDay: showDay),
      AppConstants.typePhoto => _PhotoCard(entry: entry, onDelete: onDelete, showDay: showDay),
      AppConstants.typeGps => _GpsCard(entry: entry, showDay: showDay),
      _ => _GenericCard(entry: entry, showDay: showDay),
    };
  }
}

// --- Capçalera comú ---

class _EntryHeader extends StatelessWidget {
  final DiaryEntryModel entry;
  final IconData icon;
  final Color iconColor;
  final bool showDay;
  final List<Widget> actions;

  const _EntryHeader({
    required this.entry,
    required this.icon,
    required this.iconColor,
    required this.showDay,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: iconColor),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showDay)
              Text(
                entry.dayKey,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary),
              ),
            Text(
              DiaryDateUtils.formatTime(entry.timestamp),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.5),
              ),
            ),
          ],
        ),
        const Spacer(),
        ...actions,
      ],
    );
  }
}

// --- Nota ---

class _NoteCard extends StatelessWidget {
  final DiaryEntryModel entry;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;
  final bool showDay;

  const _NoteCard({required this.entry, this.onDelete, this.onEdit, required this.showDay});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _EntryHeader(
              entry: entry,
              icon: Icons.edit_outlined,
              iconColor: const Color(0xFF457B9D),
              showDay: showDay,
              actions: [
                if (onEdit != null)
                  IconButton(icon: const Icon(Icons.edit, size: 18), onPressed: onEdit, visualDensity: VisualDensity.compact),
                if (onDelete != null)
                  IconButton(
                    icon: Icon(Icons.delete_outline, size: 18, color: theme.colorScheme.error),
                    onPressed: onDelete,
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (entry.title != null) ...[
              Text(entry.title!, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
            ],
            if (entry.text != null)
              Text(entry.text!, style: theme.textTheme.bodyMedium),
            if (entry.tags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 4,
                children: entry.tags.map((tag) => Chip(
                  label: Text(tag),
                  padding: EdgeInsets.zero,
                  labelPadding: const EdgeInsets.symmetric(horizontal: 8),
                  visualDensity: VisualDensity.compact,
                )).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// --- Foto ---

class _PhotoCard extends StatelessWidget {
  final DiaryEntryModel entry;
  final VoidCallback? onDelete;
  final bool showDay;

  const _PhotoCard({required this.entry, this.onDelete, required this.showDay});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final imageUrl = entry.thumbnailUrl ?? entry.photoUrl;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (imageUrl != null)
            GestureDetector(
              onTap: () => _openFullscreen(context),
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  height: 200,
                  color: theme.colorScheme.surface,
                  child: const Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (_, __, ___) => Container(
                  height: 200,
                  color: theme.colorScheme.errorContainer,
                  child: const Center(child: Icon(Icons.broken_image)),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: _EntryHeader(
              entry: entry,
              icon: Icons.photo_outlined,
              iconColor: const Color(0xFFE76F51),
              showDay: showDay,
              actions: [
                if (onDelete != null)
                  IconButton(
                    icon: Icon(Icons.delete_outline, size: 18, color: theme.colorScheme.error),
                    onPressed: onDelete,
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openFullscreen(BuildContext context) {
    final url = entry.photoUrl ?? entry.thumbnailUrl;
    if (url == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _PhotoFullscreen(url: url),
      ),
    );
  }
}

class _PhotoFullscreen extends StatelessWidget {
  final String url;
  const _PhotoFullscreen({required this.url});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.transparent, foregroundColor: Colors.white),
      body: Center(
        child: InteractiveViewer(
          child: CachedNetworkImage(imageUrl: url, fit: BoxFit.contain),
        ),
      ),
    );
  }
}

// --- GPS ---

class _GpsCard extends StatelessWidget {
  final DiaryEntryModel entry;
  final bool showDay;
  const _GpsCard({required this.entry, required this.showDay});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            _EntryHeader(
              entry: entry,
              icon: Icons.location_on_outlined,
              iconColor: const Color(0xFF2D6A4F),
              showDay: showDay,
            ),
            if (entry.latitude != null && entry.longitude != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '${entry.latitude!.toStringAsFixed(5)}, ${entry.longitude!.toStringAsFixed(5)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// --- Genèric ---

class _GenericCard extends StatelessWidget {
  final DiaryEntryModel entry;
  final bool showDay;
  const _GenericCard({required this.entry, required this.showDay});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: _EntryHeader(
          entry: entry,
          icon: Icons.circle_outlined,
          iconColor: Colors.grey,
          showDay: showDay,
        ),
      ),
    );
  }
}
