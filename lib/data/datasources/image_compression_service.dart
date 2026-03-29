// lib/data/datasources/image_compression_service.dart
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_errors.dart';

class ImageCompressionService {
  final _uuid = const Uuid();

  /// Comprimeix una imatge a qualitat HD i retorna el fitxer resultant
  Future<Result<File>> compressToHD(File original, {int quality = AppConstants.imageQualityHD}) async {
    try {
      if (kIsWeb) {
        // A web, retornem l'original (la compressió nativa no és disponible)
        return Success(original);
      }

      final dir = await getTemporaryDirectory();
      final outPath = p.join(dir.path, '${_uuid.v4()}_hd.jpg');

      final result = await FlutterImageCompress.compressAndGetFile(
        original.path,
        outPath,
        minWidth: AppConstants.photoMaxDimension,
        minHeight: AppConstants.photoMaxDimension,
        quality: quality,
        format: CompressFormat.jpeg,
      );

      if (result == null) {
        return Failure(const ImageFailure('Error en la compressió de la imatge'));
      }

      return Success(File(result.path));
    } catch (e) {
      return Failure(ImageFailure('Error inesperat en compressió: $e'));
    }
  }

  /// Genera una miniatura petita per la timeline
  Future<Result<File>> generateThumbnail(File original) async {
    try {
      if (kIsWeb) {
        return Success(original);
      }

      final dir = await getTemporaryDirectory();
      final outPath = p.join(dir.path, '${_uuid.v4()}_thumb.jpg');

      final result = await FlutterImageCompress.compressAndGetFile(
        original.path,
        outPath,
        minWidth: AppConstants.thumbnailMaxDimension,
        minHeight: AppConstants.thumbnailMaxDimension,
        quality: 70,
        format: CompressFormat.jpeg,
      );

      if (result == null) {
        return Failure(const ImageFailure('Error en la generació de miniatura'));
      }

      return Success(File(result.path));
    } catch (e) {
      return Failure(ImageFailure('Error inesperat en miniatura: $e'));
    }
  }

  /// Comprimeix a bytes (útil per web o preview)
  Future<Result<Uint8List>> compressToBytes(File original, {int quality = 85}) async {
    try {
      final bytes = await FlutterImageCompress.compressWithFile(
        original.path,
        quality: quality,
        format: CompressFormat.jpeg,
      );
      if (bytes == null) {
        return Failure(const ImageFailure('Error en la compressió a bytes'));
      }
      return Success(bytes);
    } catch (e) {
      return Failure(ImageFailure('Error: $e'));
    }
  }
}
