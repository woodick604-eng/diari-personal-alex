// lib/data/models/gps_point_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class GpsPointModel extends Equatable {
  final String id;
  final String userId;
  final String dayKey;
  final DateTime timestamp;
  final double latitude;
  final double longitude;
  final double accuracy;  // en metres
  final String source;    // 'auto' | 'manual'
  final DateTime createdAt;

  const GpsPointModel({
    required this.id,
    required this.userId,
    required this.dayKey,
    required this.timestamp,
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.source,
    required this.createdAt,
  });

  factory GpsPointModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return GpsPointModel(
      id: doc.id,
      userId: data['userId'] as String,
      dayKey: data['dayKey'] as String,
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      latitude: (data['latitude'] as num).toDouble(),
      longitude: (data['longitude'] as num).toDouble(),
      accuracy: (data['accuracy'] as num).toDouble(),
      source: data['source'] as String? ?? 'auto',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'dayKey': dayKey,
      'timestamp': Timestamp.fromDate(timestamp),
      'latitude': latitude,
      'longitude': longitude,
      'accuracy': accuracy,
      'source': source,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  @override
  List<Object?> get props => [id, userId, dayKey, timestamp];
}
