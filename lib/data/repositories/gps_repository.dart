// lib/data/repositories/gps_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_errors.dart';
import '../models/gps_point_model.dart';
import 'auth_repository.dart';

final gpsRepositoryProvider = Provider<GpsRepository>((ref) {
  final userId = ref.watch(userIdProvider);
  return GpsRepository(FirebaseFirestore.instance, userId);
});

class GpsRepository {
  final FirebaseFirestore _db;
  final String _userId;

  GpsRepository(this._db, this._userId);

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(AppConstants.colGpsPoints);

  Query<Map<String, dynamic>> get _userQuery =>
      _col.where('userId', isEqualTo: _userId);

  /// Guarda un punt GPS nou
  Future<Result<GpsPointModel>> savePoint(GpsPointModel point) async {
    try {
      final docRef = _col.doc();
      final newPoint = GpsPointModel(
        id: docRef.id,
        userId: point.userId,
        dayKey: point.dayKey,
        timestamp: point.timestamp,
        latitude: point.latitude,
        longitude: point.longitude,
        accuracy: point.accuracy,
        source: point.source,
        createdAt: point.createdAt,
      );
      await docRef.set(newPoint.toFirestore());
      return Success(newPoint);
    } on FirebaseException catch (e) {
      return Failure(FirestoreFailure(e.message ?? 'Error al guardar GPS', code: e.code));
    }
  }

  /// Punts GPS d'un dia, ordenats per timestamp
  Future<Result<List<GpsPointModel>>> getPointsForDay(String dayKey) async {
    try {
      final snap = await _userQuery
          .where('dayKey', isEqualTo: dayKey)
          .orderBy('timestamp')
          .get();
      return Success(snap.docs.map(GpsPointModel.fromFirestore).toList());
    } on FirebaseException catch (e) {
      return Failure(FirestoreFailure(e.message ?? 'Error GPS', code: e.code));
    }
  }

  /// Stream en temps real dels punts GPS d'un dia
  Stream<List<GpsPointModel>> watchPointsForDay(String dayKey) {
    return _userQuery
        .where('dayKey', isEqualTo: dayKey)
        .orderBy('timestamp')
        .snapshots()
        .map((snap) => snap.docs.map(GpsPointModel.fromFirestore).toList());
  }

  /// Últim punt GPS registrat (qualsevol dia)
  Future<Result<GpsPointModel?>> getLastPoint() async {
    try {
      final snap = await _userQuery
          .orderBy('timestamp', descending: true)
          .limit(1)
          .get();
      if (snap.docs.isEmpty) return const Success(null);
      return Success(GpsPointModel.fromFirestore(snap.docs.first));
    } on FirebaseException catch (e) {
      return Failure(FirestoreFailure(e.message ?? 'Error GPS', code: e.code));
    }
  }
}
