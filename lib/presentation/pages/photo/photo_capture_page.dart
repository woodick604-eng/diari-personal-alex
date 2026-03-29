// lib/presentation/pages/photo/photo_capture_page.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/datasources/image_compression_service.dart';
import '../../../data/datasources/settings_service.dart';
import '../../../data/models/diary_entry_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/diary_repository.dart';
import '../../../data/repositories/storage_repository.dart';

class PhotoCapturePage extends ConsumerStatefulWidget {
  final String? dayKey;
  const PhotoCapturePage({super.key, this.dayKey});

  @override
  ConsumerState<PhotoCapturePage> createState() => _PhotoCapturePageState();
}

class _PhotoCapturePageState extends ConsumerState<PhotoCapturePage> {
  final _picker = ImagePicker();
  final _compression = ImageCompressionService();
  final _uuid = const Uuid();

  File? _selectedFile;
  String? _uploading; // descripció de l'estat
  double _uploadProgress = 0;
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Afegir fotografia')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Preview de la imatge seleccionada
            Expanded(
              child: _selectedFile == null
                  ? _buildPickerOptions(context, theme)
                  : _buildPreview(theme),
            ),
            const SizedBox(height: 24),

            if (_uploading != null) ...[
              Text(_uploading!, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: _uploadProgress > 0 ? _uploadProgress : null),
              const SizedBox(height: 16),
            ],

            if (_selectedFile != null && _uploading == null && !_done)
              ElevatedButton.icon(
                onPressed: _uploadPhoto,
                icon: const Icon(Icons.cloud_upload_outlined),
                label: const Text('Pujar fotografia'),
              ),

            if (_done)
              FilledButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.check),
                label: const Text('Fotografia guardada'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPickerOptions(BuildContext context, ThemeData theme) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_photo_alternate_outlined, size: 80, color: theme.colorScheme.primary.withOpacity(0.5)),
        const SizedBox(height: 24),
        Text('Selecciona una fotografia', style: theme.textTheme.headlineMedium, textAlign: TextAlign.center),
        const SizedBox(height: 32),
        OutlinedButton.icon(
          onPressed: () => _pick(ImageSource.camera),
          icon: const Icon(Icons.camera_alt_outlined),
          label: const Text('Fer fotos'),
          style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _pick(ImageSource.gallery),
          icon: const Icon(Icons.photo_library_outlined),
          label: const Text('Galeria del dispositiu'),
          style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
        ),
      ],
    );
  }

  Widget _buildPreview(ThemeData theme) {
    return Column(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.file(_selectedFile!, fit: BoxFit.cover, width: double.infinity),
          ),
        ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: _done ? null : () => setState(() { _selectedFile = null; }),
          icon: const Icon(Icons.change_circle_outlined),
          label: const Text('Canviar imatge'),
        ),
      ],
    );
  }

  Future<void> _pick(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 100);
    if (picked == null) return;
    setState(() => _selectedFile = File(picked.path));
  }

  Future<void> _uploadPhoto() async {
    if (_selectedFile == null) return;
    final settings = ref.read(appSettingsProvider);
    final userId = ref.read(userIdProvider);
    final storageRepo = ref.read(storageRepositoryProvider);
    final diaryRepo = ref.read(diaryRepositoryProvider);
    final entryId = _uuid.v4();
    final dayKey = widget.dayKey ?? DiaryDateUtils.todayKey();
    final now = DateTime.now();

    setState(() { _uploading = 'Comprimint imatge...'; _uploadProgress = 0; });

    // 1. Comprimir a HD
    final hdResult = await _compression.compressToHD(
      _selectedFile!,
      quality: settings.imageQuality,
    );
    if (hdResult.isFailure) {
      _showError(hdResult.failure.message);
      return;
    }

    // 2. Generar miniatura
    setState(() => _uploading = 'Generant miniatura...');
    final thumbResult = await _compression.generateThumbnail(_selectedFile!);
    if (thumbResult.isFailure) {
      _showError(thumbResult.failure.message);
      return;
    }

    // 3. Pujar foto HD
    setState(() { _uploading = 'Pujant fotografia HD...'; _uploadProgress = 0.3; });
    final photoUrlResult = await storageRepo.uploadPhoto(
      file: hdResult.value,
      dayKey: dayKey,
      entryId: entryId,
    );
    if (photoUrlResult.isFailure) {
      _showError(photoUrlResult.failure.message);
      return;
    }

    // 4. Pujar miniatura
    setState(() { _uploading = 'Pujant miniatura...'; _uploadProgress = 0.7; });
    final thumbUrlResult = await storageRepo.uploadThumbnail(
      file: thumbResult.value,
      dayKey: dayKey,
      entryId: entryId,
    );

    // 5. Guardar metadades a Firestore
    setState(() { _uploading = 'Guardant metadades...'; _uploadProgress = 0.9; });
    final entry = DiaryEntryModel(
      id: entryId,
      userId: userId,
      dayKey: dayKey,
      timestamp: now,
      type: AppConstants.typePhoto,
      photoUrl: photoUrlResult.value,
      thumbnailUrl: thumbUrlResult.isSuccess ? thumbUrlResult.value : null,
      createdAt: now,
      updatedAt: now,
    );

    final saveResult = await diaryRepo.createEntry(entry);
    if (!mounted) return;

    saveResult.when(
      success: (_) => setState(() { _uploading = null; _done = true; }),
      failure: (f) => _showError(f.message),
    );
  }

  void _showError(String msg) {
    setState(() => _uploading = null);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }
}
