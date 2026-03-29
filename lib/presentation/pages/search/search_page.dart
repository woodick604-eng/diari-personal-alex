// lib/presentation/pages/search/search_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/models/diary_entry_model.dart';
import '../../../data/repositories/diary_repository.dart';
import '../../widgets/timeline/entry_card.dart';
import '../../widgets/common/empty_state_widget.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _queryCtrl = TextEditingController();
  String? _selectedType;
  DateTimeRange? _dateRange;
  List<DiaryEntryModel> _results = [];
  bool _loading = false;
  bool _searched = false;

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    setState(() { _loading = true; _searched = true; });
    final repo = ref.read(diaryRepositoryProvider);
    final result = await repo.searchEntries(
      query: _queryCtrl.text.isEmpty ? null : _queryCtrl.text,
      type: _selectedType,
      fromDate: _dateRange?.start,
      toDate: _dateRange?.end,
    );
    setState(() {
      _loading = false;
      _results = result.isSuccess ? result.value : [];
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Cercar al diari')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Camp de cerca
                TextField(
                  controller: _queryCtrl,
                  decoration: InputDecoration(
                    hintText: 'Cerca per text...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _queryCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () { _queryCtrl.clear(); setState(() {}); },
                          )
                        : null,
                  ),
                  onSubmitted: (_) => _search(),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),

                // Filtres
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      // Filtre per tipus
                      _FilterChip(
                        label: 'Tots',
                        selected: _selectedType == null,
                        onSelected: (_) => setState(() => _selectedType = null),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Notes',
                        selected: _selectedType == AppConstants.typeNote,
                        onSelected: (_) => setState(() => _selectedType = AppConstants.typeNote),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Fotos',
                        selected: _selectedType == AppConstants.typePhoto,
                        onSelected: (_) => setState(() => _selectedType = AppConstants.typePhoto),
                      ),
                      const SizedBox(width: 8),
                      // Filtre per dates
                      ActionChip(
                        avatar: const Icon(Icons.date_range, size: 16),
                        label: Text(_dateRange == null
                            ? 'Dates'
                            : '${_dateRange!.start.day}/${_dateRange!.start.month} – ${_dateRange!.end.day}/${_dateRange!.end.month}'),
                        onPressed: _pickDateRange,
                      ),
                      if (_dateRange != null) ...[
                        const SizedBox(width: 4),
                        IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () => setState(() => _dateRange = null),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _search,
                  icon: const Icon(Icons.search),
                  label: const Text('Cercar'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : !_searched
                    ? Center(
                        child: Text(
                          'Introdueix un terme i cerca',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.5),
                          ),
                        ),
                      )
                    : _results.isEmpty
                        ? const EmptyStateWidget(
                            icon: Icons.search_off,
                            title: 'Cap resultat',
                            message: 'Prova amb altres termes o filtres.',
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _results.length,
                            itemBuilder: (context, index) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: EntryCard(
                                entry: _results[index],
                                showDay: true,
                              ),
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: now,
      initialDateRange: _dateRange,
    );
    if (range != null) setState(() => _dateRange = range);
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
    );
  }
}
