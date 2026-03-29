// lib/core/constants/app_constants.dart

class AppConstants {
  AppConstants._();

  // Firestore collections
  static const String colUsers = 'users';
  static const String colDiaryDays = 'diary_days';
  static const String colDiaryEntries = 'diary_entries';
  static const String colGpsPoints = 'gps_points';
  static const String colMedia = 'media';

  // Storage paths
  static const String storagePhotos = 'photos';
  static const String storageThumbnails = 'thumbnails';

  // Hive boxes
  static const String hiveSettings = 'settings';
  static const String hivePendingUploads = 'pending_uploads';

  // GPS
  static const int gpsIntervalMinutes = 30;
  static const double gpsMinDistanceMeters = 50.0;
  static const int gpsDesiredAccuracy = 50; // metres

  // Image compression
  static const int imageQualityHD = 85;
  static const int thumbnailMaxDimension = 400;
  static const int photoMaxDimension = 1920;

  // Pagination
  static const int pageSize = 20;
  static const int daysPageSize = 10;

  // Entry types
  static const String typeNote = 'note';
  static const String typePhoto = 'photo';
  static const String typeGps = 'gps';
  static const String typeLocation = 'location';
}
