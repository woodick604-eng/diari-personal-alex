// lib/data/repositories/diary_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_errors.dart';
import '../models/diary_entry_model.dart';
import '../models/diary_day_model.dart';
import 'auth_repository.dart';

final diaryRepositoryProvider = Provider<DiaryRepository>((ref) {
  final userId = ref.watch(userIdProvider);
  return DiaryRepository(FirebaseFirestore.instance, userId);
});

class DiaryRepository {
  final FirebaseFirestore _db;
  final String _userId;

  DiaryRepository(this._db, this._userId);

  // --- COL·LECCIONS ---

  CollectionReference<Map<String, dynamic>> get _entriesCol =>
      _db.collection(AppConstants.colDiaryEntries);

  CollectionReference<Map<String, dynamic>> get _daysCol =>
      _db.collection(AppConstants.colDiaryDays);

  // Filtre base per userId (sempre aplica a totes les consultes)
  Query<Map<String, dynamic>> get _userEntriesQuery =>
      _entriesCol.where('userId', isEqualTo: _userId);

  Query<Map<String, dynamic>> get _userDaysQuery =>
      _daysCol.where('userId', isEqualTo: _userId);

  // --- ENTRIES ---

  /// Stream continu d'entrades d'un dia
  Stream<List<DiaryEntryModel>> watchEntriesForDay(String dayKey) {
    return _userEntriesQuery
        .where('dayKey', isEqualTo: dayKey)
        .orderBy('timestamp')
        .snapshots()
        .map((snap) => snap.docs.map(DiaryEntryModel.fromFirestore).toList());
  }

  /// Carrega entrades amb paginació
  Future<Result<List<DiaryEntryModel>>> getEntriesForDay(String dayKey) async {
    try {
      final snap = await _userEntriesQuery
          .where('dayKey', isEqualTo: dayKey)
          .orderBy('timestamp')
          .get();
      return Success(snap.docs.map(DiaryEntryModel.fromFirestore).toList());
    } on FirebaseException catch (e) {
      return Failure(FirestoreFailure(e.message ?? 'Error Firestore', code: e.code));
    }
  }

  /// Obté una entrada específica pel seu ID
  Future<Result<DiaryEntryModel>> getEntryById(String id) async {
    try {
      final doc = await _entriesCol.doc(id).get();
      if (!doc.exists) return Failure(const FirestoreFailure('No existeix l\'entrada'));
      return Success(DiaryEntryModel.fromFirestore(doc));
    } on FirebaseException catch (e) {
      return Failure(FirestoreFailure(e.message ?? 'Error entry', code: e.code));
    }
  }

  /// Crea una nova entrada i actualitza el resum del dia
  Future<Result<DiaryEntryModel>> createEntry(DiaryEntryModel entry) async {
    try {
      final docRef = _entriesCol.doc();
      final newEntry = entry.copyWith(id: docRef.id);
      await docRef.set(newEntry.toFirestore());
      await _updateDaySummary(entry.dayKey);
      return Success(newEntry);
    } on FirebaseException catch (e) {
      return Failure(FirestoreFailure(e.message ?? 'Error al crear entrada', code: e.code));
    }
  }

  /// Actualitza una entrada existent
  Future<Result<void>> updateEntry(DiaryEntryModel entry) async {
    try {
      await _entriesCol.doc(entry.id).update(entry.toFirestore());
      return const Success(null);
    } on FirebaseException catch (e) {
      return Failure(FirestoreFailure(e.message ?? 'Error al actualitzar', code: e.code));
    }
  }

  /// Elimina una entrada
  Future<Result<void>> deleteEntry(String entryId, String dayKey) async {
    try {
      await _entriesCol.doc(entryId).delete();
      await _updateDaySummary(dayKey);
      return const Success(null);
    } on FirebaseException catch (e) {
      return Failure(FirestoreFailure(e.message ?? 'Error al eliminar', code: e.code));
    }
  }

  // --- CERCA ---

  Future<Result<List<DiaryEntryModel>>> searchEntries({
    String? query,
    String? type,
    String? tag,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    try {
      Query<Map<String, dynamic>> q = _userEntriesQuery;

      if (type != null) {
        q = q.where('type', isEqualTo: type);
      }
      if (tag != null) {
        q = q.where('tags', arrayContains: tag);
      }
      if (fromDate != null) {
        q = q.where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(fromDate));
      }
      if (toDate != null) {
        q = q.where('timestamp', isLessThanOrEqualTo: Timestamp.fromDate(toDate));
      }

      q = q.orderBy('timestamp', descending: true).limit(100);
      final snap = await q.get();
      var results = snap.docs.map(DiaryEntryModel.fromFirestore).toList();

      // Cerca de text al client (Firestore no fa full-text search natiu)
      if (query != null && query.isNotEmpty) {
        final lower = query.toLowerCase();
        results = results.where((e) {
          return (e.title?.toLowerCase().contains(lower) ?? false) ||
              (e.text?.toLowerCase().contains(lower) ?? false);
        }).toList();
      }

      return Success(results);
    } on FirebaseException catch (e) {
      return Failure(FirestoreFailure(e.message ?? 'Error a la cerca', code: e.code));
    }
  }

  // --- DIES ---

  /// Stream de dies ordenats descendent (el més recent primer)
  Stream<List<DiaryDayModel>> watchDays({int limit = 30}) {
    return _userDaysQuery
        .orderBy('date', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(DiaryDayModel.fromFirestore).toList());
  }

  Future<Result<DiaryDayModel?>> getDayById(String dayKey) async {
    try {
      final doc = await _daysCol.doc('${_userId}_$dayKey').get();
      if (!doc.exists) return const Success(null);
      return Success(DiaryDayModel.fromFirestore(doc));
    } on FirebaseException catch (e) {
      return Failure(FirestoreFailure(e.message ?? 'Error al obtenir dia', code: e.code));
    }
  }

  /// Actualitza (o crea) el document de resum del dia
  Future<void> _updateDaySummary(String dayKey) async {
    final dayDocId = '${_userId}_$dayKey';
    final dayDocRef = _daysCol.doc(dayDocId);

    // Recompta les entrades del dia
    final snap = await _userEntriesQuery.where('dayKey', isEqualTo: dayKey).get();
    final entries = snap.docs.map(DiaryEntryModel.fromFirestore).toList();

    final entryCount = entries.length;
    final photoCount = entries.where((e) => e.isPhoto).length;
    final gpsCount = entries.where((e) => e.isGps).length;

    final dayDate = DateTime.parse(dayKey);

    await dayDocRef.set({
      'userId': _userId,
      'dayKey': dayKey,
      'date': Timestamp.fromDate(dayDate),
      'entryCount': entryCount,
      'photoCount': photoCount,
      'gpsPointCount': gpsCount,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
