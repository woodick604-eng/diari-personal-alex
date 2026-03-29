// lib/presentation/pages/note/create_note_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/diary_entry_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/diary_repository.dart';
import '../../widgets/common/loading_button.dart';
import '../../widgets/note/tag_input_widget.dart';

class CreateNotePage extends ConsumerStatefulWidget {
  final String? dayKey;
  final String? entryId; // si és edició

  const CreateNotePage({super.key, this.dayKey, this.entryId});

  @override
  ConsumerState<CreateNotePage> createState() => _CreateNotePageState();
}

class _CreateNotePageState extends ConsumerState<CreateNotePage> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _textCtrl = TextEditingController();
  List<String> _tags = [];
  bool _loading = false;
  bool _loadingEntry = false;
  DiaryEntryModel? _existingEntry;
  DateTime _timestamp = DateTime.now();

  String get _effectiveDayKey => widget.dayKey ?? DiaryDateUtils.dayKey(_timestamp);

  bool get _isEditing => widget.entryId != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) _loadExistingEntry();
  }

  Future<void> _loadExistingEntry() async {
    setState(() => _loadingEntry = true);
    final repo = ref.read(diaryRepositoryProvider);
    final result = await repo.getEntryById(widget.entryId!);
    
    if (mounted) {
      result.when(
        success: (entry) {
          setState(() {
            _existingEntry = entry;
            _titleCtrl.text = entry.title ?? '';
            _textCtrl.text = entry.text ?? '';
            _tags = List.from(entry.tags);
            _timestamp = entry.timestamp;
            _loadingEntry = false;
          });
        },
        failure: (f) {
          setState(() => _loadingEntry = false);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(f.message)));
          context.pop();
        },
      );
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final userId = ref.read(userIdProvider);
    final repo = ref.read(diaryRepositoryProvider);
    final now = DateTime.now();

    final entry = DiaryEntryModel(
      id: _existingEntry?.id ?? const Uuid().v4(),
      userId: userId,
      dayKey: _effectiveDayKey,
      timestamp: _timestamp,
      type: AppConstants.typeNote,
      title: _titleCtrl.text.trim().isEmpty ? null : _titleCtrl.text.trim(),
      text: _textCtrl.text.trim(),
      tags: _tags,
      createdAt: _existingEntry?.createdAt ?? now,
      updatedAt: now,
    );

    final result = _isEditing
        ? await repo.updateEntry(entry)
        : await repo.createEntry(entry);

    if (!mounted) return;
    setState(() => _loading = false);

    result.when(
      success: (_) => context.pop(),
      failure: (f) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(f.message), backgroundColor: Colors.red),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_loadingEntry) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar nota' : 'Nova nota'),
        actions: [
          TextButton(
            onPressed: _loading ? null : _save,
            child: _loading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Guardar'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Timestamp
            InkWell(
              onTap: () => _pickDateTime(context),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  border: Border.all(color: theme.colorScheme.outline.withOpacity(0.5)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.access_time, color: theme.colorScheme.primary, size: 20),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Data i hora', style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        )),
                        Text(
                          DiaryDateUtils.formatFull(_timestamp),
                          style: theme.textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const Spacer(),
                    const Icon(Icons.edit_outlined, size: 16),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Títol opcional
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Títol (opcional)',
                prefixIcon: Icon(Icons.title),
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 16),

            // Cos del text
            TextFormField(
              controller: _textCtrl,
              maxLines: null,
              minLines: 8,
              decoration: const InputDecoration(
                labelText: 'Escriu aquí...',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'El text no pot estar buit';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Etiquetes
            TagInputWidget(
              initialTags: _tags,
              onTagsChanged: (tags) => setState(() => _tags = tags),
            ),

            const SizedBox(height: 32),
            LoadingButton(
              onPressed: _save,
              loading: _loading,
              label: _isEditing ? 'Actualitzar nota' : 'Guardar nota',
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDateTime(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: _timestamp,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (date == null || !context.mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_timestamp),
    );
    if (time == null) return;

    setState(() {
      _timestamp = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }
}
