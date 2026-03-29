// lib/data/repositories/storage_repository.dart
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_errors.dart';
import 'auth_repository.dart';

final storageRepositoryProvider = Provider<StorageRepository>((ref) {
  final userId = ref.watch(userIdProvider);
  return StorageRepository(FirebaseStorage.instance, userId);
});

class StorageRepository {
  final FirebaseStorage _storage;
  final String _userId;

  StorageRepository(this._storage, this._userId);

  /// Puja una foto (versió HD comprimida) i retorna la URL de descàrrega
  Future<Result<String>> uploadPhoto({
    required File file,
    required String dayKey,
    required String entryId,
  }) async {
    try {
      final ext = p.extension(file.path);
      final ref = _storage.ref(
        '${AppConstants.storagePhotos}/$_userId/$dayKey/$entryId$ext',
      );
      final task = await ref.putFile(
        file,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      final url = await task.ref.getDownloadURL();
      return Success(url);
    } on FirebaseException catch (e) {
      return Failure(StorageFailure(e.message ?? 'Error al pujar foto', code: e.code));
    } catch (e) {
      return Failure(StorageFailure('Error inesperat: $e'));
    }
  }

  /// Puja una miniatura i retorna la URL
  Future<Result<String>> uploadThumbnail({
    required File file,
    required String dayKey,
    required String entryId,
  }) async {
    try {
      final ref = _storage.ref(
        '${AppConstants.storageThumbnails}/$_userId/$dayKey/${entryId}_thumb.jpg',
      );
      final task = await ref.putFile(
        file,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      final url = await task.ref.getDownloadURL();
      return Success(url);
    } on FirebaseException catch (e) {
      return Failure(StorageFailure(e.message ?? 'Error al pujar miniatura', code: e.code));
    }
  }

  /// Elimina una foto de Storage
  Future<Result<void>> deletePhoto(String photoUrl) async {
    try {
      final ref = _storage.refFromURL(photoUrl);
      await ref.delete();
      return const Success(null);
    } on FirebaseException catch (e) {
      // Si ja no existeix, no és un error crític
      if (e.code == 'object-not-found') return const Success(null);
      return Failure(StorageFailure(e.message ?? 'Error al eliminar foto', code: e.code));
    }
  }

  /// Retorna un UploadTask per poder mostrar progrés
  UploadTask uploadPhotoWithProgress({
    required File file,
    required String dayKey,
    required String entryId,
  }) {
    final ext = p.extension(file.path);
    final ref = _storage.ref(
      '${AppConstants.storagePhotos}/$_userId/$dayKey/$entryId$ext',
    );
    return ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );
  }
}
