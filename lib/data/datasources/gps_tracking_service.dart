// lib/data/datasources/gps_tracking_service.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_errors.dart';
import '../../core/utils/date_utils.dart';
import '../models/gps_point_model.dart';
import '../repositories/gps_repository.dart';
import '../repositories/auth_repository.dart';

final gpsTrackingServiceProvider = Provider<GpsTrackingService>((ref) {
  final gpsRepo = ref.watch(gpsRepositoryProvider);
  final userId = ref.watch(userIdProvider);
  return GpsTrackingService(gpsRepo, userId);
});

// Últim punt GPS conegut
final lastGpsPointProvider = StateProvider<GpsPointModel?>((ref) => null);

class GpsTrackingService {
  final GpsRepository _gpsRepo;
  final String _userId;
  Timer? _periodicTimer;
  bool _isTracking = false;

  GpsTrackingService(this._gpsRepo, this._userId);

  bool get isTracking => _isTracking;

  /*
   * NOTA SOBRE ANDROID BACKGROUND LOCATION:
   * --------------------------------------
   * Per a un seguiment professional i sense talls (cada 30 minuts real),
   * Android (API 29+) exigeix:
   * 1. Permís ACCESS_BACKGROUND_LOCATION al Manifest (ja declarat).
   * 2. Un 'Foreground Service' amb canal de notificació (per evitar que el SO mati el Timer).
   * La implementació actual usa un Timer funcional en primer pla.
   * Per estendre-ho a segon pla pur de sistema, s'haurà de registrar un callback a 
   * 'flutter_background_service' que invoqui aquest mateix _recordCurrentPosition().
   */
  Future<Result<bool>> requestPermissions() async {
    if (kIsWeb) {
      // A web, Geolocator gestiona permisos via browser
      final permission = await Geolocator.requestPermission();
      return Success(permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse);
    }

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return const Failure(GpsFailure('El servei de localització està desactivat'));
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return const Failure(GpsFailure('Permís de localització denegat'));
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return const Failure(GpsFailure(
        'Permís de localització denegat permanentment. Activa\'l des de la configuració.',
      ));
    }

    return const Success(true);
  }

  /// Obté la posició actual una sola vegada
  Future<Result<Position>> getCurrentPosition() async {
    try {
      final permResult = await requestPermissions();
      if (permResult.isFailure) return Failure(permResult.failure);

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 15),
      );
      return Success(position);
    } on LocationServiceDisabledException {
      return const Failure(GpsFailure('Servei de localització desactivat'));
    } on PermissionDeniedException catch (e) {
      return Failure(GpsFailure('Permís denegat: $e'));
    } catch (e) {
      return Failure(GpsFailure('Error de localització: $e'));
    }
  }

  /// Inicia el seguiment periòdic GPS cada N minuts
  Future<Result<void>> startPeriodicTracking({int intervalMinutes = AppConstants.gpsIntervalMinutes}) async {
    if (_isTracking) return const Success(null);

    final permResult = await requestPermissions();
    if (permResult.isFailure) return Failure(permResult.failure);

    _isTracking = true;

    // Registra immediatament la posició actual
    await _recordCurrentPosition();

    // Programa el registre periòdic
    _periodicTimer = Timer.periodic(
      Duration(minutes: intervalMinutes),
      (_) => _recordCurrentPosition(),
    );

    return const Success(null);
  }

  /// Atura el seguiment periòdic
  void stopPeriodicTracking() {
    _periodicTimer?.cancel();
    _periodicTimer = null;
    _isTracking = false;
  }

  /// Registra la posició actual i la guarda a Firestore
  Future<void> _recordCurrentPosition() async {
    final posResult = await getCurrentPosition();
    if (posResult.isFailure) return;

    final position = posResult.value;
    final now = DateTime.now();

    final point = GpsPointModel(
      id: '',
      userId: _userId,
      dayKey: DiaryDateUtils.dayKey(now),
      timestamp: now,
      latitude: position.latitude,
      longitude: position.longitude,
      accuracy: position.accuracy,
      source: 'auto',
      createdAt: now,
    );

    await _gpsRepo.savePoint(point);
  }

  /// Registra un punt manualment (per exemple, quan l'usuari ho vol fer explícitament)
  Future<Result<GpsPointModel>> recordManualPoint() async {
    final posResult = await getCurrentPosition();
    if (posResult.isFailure) return Failure(posResult.failure);

    final position = posResult.value;
    final now = DateTime.now();

    final point = GpsPointModel(
      id: '',
      userId: _userId,
      dayKey: DiaryDateUtils.dayKey(now),
      timestamp: now,
      latitude: position.latitude,
      longitude: position.longitude,
      accuracy: position.accuracy,
      source: 'manual',
      createdAt: now,
    );

    return _gpsRepo.savePoint(point);
  }

  void dispose() {
    stopPeriodicTracking();
  }
}
