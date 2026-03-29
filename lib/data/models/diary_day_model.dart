// lib/data/models/diary_day_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class DiaryDayModel extends Equatable {
  final String id;        // = dayKey (YYYY-MM-DD)
  final String userId;
  final String dayKey;
  final DateTime date;
  final int entryCount;
  final int photoCount;
  final int gpsPointCount;
  final double? firstLat;
  final double? firstLng;
  final String? summary;  // resum auto o manual
  final DateTime updatedAt;

  const DiaryDayModel({
    required this.id,
    required this.userId,
    required this.dayKey,
    required this.date,
    this.entryCount = 0,
    this.photoCount = 0,
    this.gpsPointCount = 0,
    this.firstLat,
    this.firstLng,
    this.summary,
    required this.updatedAt,
  });

  bool get hasGps => gpsPointCount > 0;
  bool get hasPhotos => photoCount > 0;

  factory DiaryDayModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DiaryDayModel(
      id: doc.id,
      userId: data['userId'] as String,
      dayKey: data['dayKey'] as String,
      date: (data['date'] as Timestamp).toDate(),
      entryCount: data['entryCount'] as int? ?? 0,
      photoCount: data['photoCount'] as int? ?? 0,
      gpsPointCount: data['gpsPointCount'] as int? ?? 0,
      firstLat: (data['firstLat'] as num?)?.toDouble(),
      firstLng: (data['firstLng'] as num?)?.toDouble(),
      summary: data['summary'] as String?,
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'dayKey': dayKey,
      'date': Timestamp.fromDate(date),
      'entryCount': entryCount,
      'photoCount': photoCount,
      'gpsPointCount': gpsPointCount,
      if (firstLat != null) 'firstLat': firstLat,
      if (firstLng != null) 'firstLng': firstLng,
      if (summary != null) 'summary': summary,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  @override
  List<Object?> get props => [id, userId, dayKey];
}
