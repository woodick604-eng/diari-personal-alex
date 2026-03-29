// lib/data/models/diary_entry_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

import '../../core/constants/app_constants.dart';

class DiaryEntryModel extends Equatable {
  final String id;
  final String userId;
  final String dayKey;       // format: "YYYY-MM-DD"
  final DateTime timestamp;  // moment de l'entrada
  final String type;         // note | photo | gps | location
  final String? title;
  final String? text;
  final String? photoUrl;
  final String? thumbnailUrl;
  final double? latitude;
  final double? longitude;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  const DiaryEntryModel({
    required this.id,
    required this.userId,
    required this.dayKey,
    required this.timestamp,
    required this.type,
    this.title,
    this.text,
    this.photoUrl,
    this.thumbnailUrl,
    this.latitude,
    this.longitude,
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isNote => type == AppConstants.typeNote;
  bool get isPhoto => type == AppConstants.typePhoto;
  bool get isGps => type == AppConstants.typeGps;

  factory DiaryEntryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DiaryEntryModel(
      id: doc.id,
      userId: data['userId'] as String,
      dayKey: data['dayKey'] as String,
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      type: data['type'] as String,
      title: data['title'] as String?,
      text: data['text'] as String?,
      photoUrl: data['photoUrl'] as String?,
      thumbnailUrl: data['thumbnailUrl'] as String?,
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
      tags: List<String>.from(data['tags'] ?? []),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'dayKey': dayKey,
      'timestamp': Timestamp.fromDate(timestamp),
      'type': type,
      if (title != null) 'title': title,
      if (text != null) 'text': text,
      if (photoUrl != null) 'photoUrl': photoUrl,
      if (thumbnailUrl != null) 'thumbnailUrl': thumbnailUrl,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      'tags': tags,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  DiaryEntryModel copyWith({
    String? id,
    String? userId,
    String? dayKey,
    DateTime? timestamp,
    String? type,
    String? title,
    String? text,
    String? photoUrl,
    String? thumbnailUrl,
    double? latitude,
    double? longitude,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DiaryEntryModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      dayKey: dayKey ?? this.dayKey,
      timestamp: timestamp ?? this.timestamp,
      type: type ?? this.type,
      title: title ?? this.title,
      text: text ?? this.text,
      photoUrl: photoUrl ?? this.photoUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [id, userId, dayKey, timestamp, type];
}
