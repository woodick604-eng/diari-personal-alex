// lib/data/datasources/settings_service.dart
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings_model.dart';

final settingsServiceProvider = Provider<SettingsService>((ref) {
  return SettingsService();
});

final appSettingsProvider = StateNotifierProvider<AppSettingsNotifier, AppSettingsModel>((ref) {
  final service = ref.watch(settingsServiceProvider);
  return AppSettingsNotifier(service);
});

class SettingsService {
  static const String _key = 'app_settings_v1';

  Future<AppSettingsModel> load() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_key);
    if (json == null) return const AppSettingsModel();
    return AppSettingsModel.fromMap(jsonDecode(json) as Map<String, dynamic>);
  }

  Future<void> save(AppSettingsModel settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(settings.toMap()));
  }
}

class AppSettingsNotifier extends StateNotifier<AppSettingsModel> {
  final SettingsService _service;

  AppSettingsNotifier(this._service) : super(const AppSettingsModel()) {
    _load();
  }

  Future<void> _load() async {
    final settings = await _service.load();
    state = settings;
  }

  Future<void> update(AppSettingsModel Function(AppSettingsModel) updater) async {
    state = updater(state);
    await _service.save(state);
  }

  Future<void> toggleGpsTracking() async {
    await update((s) => s.copyWith(gpsTrackingEnabled: !s.gpsTrackingEnabled));
  }

  Future<void> toggleSaveOriginal() async {
    await update((s) => s.copyWith(saveOriginalPhoto: !s.saveOriginalPhoto));
  }

  Future<void> setImageQuality(int quality) async {
    await update((s) => s.copyWith(imageQuality: quality.clamp(50, 100)));
  }

  Future<void> setGpsInterval(int minutes) async {
    await update((s) => s.copyWith(gpsIntervalMinutes: minutes));
  }

  Future<void> setThemeMode(String mode) async {
    await update((s) => s.copyWith(themeMode: mode));
  }
}
