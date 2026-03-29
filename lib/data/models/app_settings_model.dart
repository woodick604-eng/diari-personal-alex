// lib/data/models/app_settings_model.dart

class AppSettingsModel {
  final bool gpsTrackingEnabled;
  final bool saveOriginalPhoto;
  final int imageQuality;         // 1-100
  final int gpsIntervalMinutes;   // 15, 30, 60
  final String themeMode;         // 'system' | 'light' | 'dark'

  const AppSettingsModel({
    this.gpsTrackingEnabled = false,
    this.saveOriginalPhoto = false,
    this.imageQuality = 85,
    this.gpsIntervalMinutes = 30,
    this.themeMode = 'system',
  });

  AppSettingsModel copyWith({
    bool? gpsTrackingEnabled,
    bool? saveOriginalPhoto,
    int? imageQuality,
    int? gpsIntervalMinutes,
    String? themeMode,
  }) {
    return AppSettingsModel(
      gpsTrackingEnabled: gpsTrackingEnabled ?? this.gpsTrackingEnabled,
      saveOriginalPhoto: saveOriginalPhoto ?? this.saveOriginalPhoto,
      imageQuality: imageQuality ?? this.imageQuality,
      gpsIntervalMinutes: gpsIntervalMinutes ?? this.gpsIntervalMinutes,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  Map<String, dynamic> toMap() => {
    'gpsTrackingEnabled': gpsTrackingEnabled,
    'saveOriginalPhoto': saveOriginalPhoto,
    'imageQuality': imageQuality,
    'gpsIntervalMinutes': gpsIntervalMinutes,
    'themeMode': themeMode,
  };

  factory AppSettingsModel.fromMap(Map<String, dynamic> map) {
    return AppSettingsModel(
      gpsTrackingEnabled: map['gpsTrackingEnabled'] as bool? ?? false,
      saveOriginalPhoto: map['saveOriginalPhoto'] as bool? ?? false,
      imageQuality: map['imageQuality'] as int? ?? 85,
      gpsIntervalMinutes: map['gpsIntervalMinutes'] as int? ?? 30,
      themeMode: map['themeMode'] as String? ?? 'system',
    );
  }
}
