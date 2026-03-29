// lib/presentation/pages/settings/settings_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../data/datasources/gps_tracking_service.dart';
import '../../../data/datasources/settings_service.dart';
import '../../../data/repositories/auth_repository.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final settingsNotifier = ref.read(appSettingsProvider.notifier);
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Configuració')),
      body: ListView(
        children: [
          // Compte
          _SectionHeader(title: 'Compte'),
          ListTile(
            leading: CircleAvatar(
              backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
              child: Icon(Icons.person_outline, color: theme.colorScheme.primary),
            ),
            title: Text(user?.email ?? 'Usuari'),
            subtitle: const Text('Compte actiu'),
          ),
          ListTile(
            leading: Icon(Icons.logout, color: theme.colorScheme.error),
            title: Text('Tancar sessió', style: TextStyle(color: theme.colorScheme.error)),
            onTap: () => _confirmLogout(context, ref),
          ),

          const Divider(),

          // GPS
          _SectionHeader(title: 'Seguiment GPS'),
          SwitchListTile(
            secondary: const Icon(Icons.location_on_outlined),
            title: const Text('GPS periòdic actiu'),
            subtitle: Text('Registra la ubicació cada ${settings.gpsIntervalMinutes} min'),
            value: settings.gpsTrackingEnabled,
            onChanged: (v) async {
              await settingsNotifier.toggleGpsTracking();
              final gpsService = ref.read(gpsTrackingServiceProvider);
              if (v) {
                await gpsService.startPeriodicTracking(
                  intervalMinutes: settings.gpsIntervalMinutes,
                );
              } else {
                gpsService.stopPeriodicTracking();
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.timer_outlined),
            title: const Text('Interval de registre GPS'),
            subtitle: Text('${settings.gpsIntervalMinutes} minuts'),
            trailing: const Icon(Icons.chevron_right),
            enabled: settings.gpsTrackingEnabled,
            onTap: () => _pickGpsInterval(context, ref, settings.gpsIntervalMinutes),
          ),

          const Divider(),

          // Fotografies
          _SectionHeader(title: 'Fotografies'),
          SwitchListTile(
            secondary: const Icon(Icons.save_outlined),
            title: const Text('Guardar original'),
            subtitle: const Text('A més de la versió comprimida HD'),
            value: settings.saveOriginalPhoto,
            onChanged: (_) => settingsNotifier.toggleSaveOriginal(),
          ),
          ListTile(
            leading: const Icon(Icons.high_quality_outlined),
            title: const Text('Qualitat de compressió'),
            subtitle: Text('${settings.imageQuality}%'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _pickImageQuality(context, ref, settings.imageQuality),
          ),

          const Divider(),

          // Aparença
          _SectionHeader(title: 'Aparença'),
          ListTile(
            leading: const Icon(Icons.brightness_6_outlined),
            title: const Text('Tema'),
            subtitle: Text(_themeLabel(settings.themeMode)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _pickTheme(context, ref, settings.themeMode),
          ),

          const Divider(),

          // Informació
          _SectionHeader(title: 'Informació'),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Versió'),
            subtitle: Text('1.0.0'),
          ),
        ],
      ),
    );
  }

  String _themeLabel(String mode) {
    switch (mode) {
      case 'light': return 'Clar';
      case 'dark': return 'Fosc';
      default: return 'Automàtic (sistema)';
    }
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tancar sessió'),
        content: const Text('Segur que vols tancar la sessió?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel·lar')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Tancar sessió'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    final repo = ref.read(authRepositoryProvider);
    await repo.signOut();
    if (context.mounted) context.go(AppRoutes.login);
  }

  Future<void> _pickGpsInterval(BuildContext context, WidgetRef ref, int current) async {
    final options = [15, 30, 60, 120];
    await showDialog(
      context: context,
      builder: (_) => SimpleDialog(
        title: const Text('Interval GPS'),
        children: options.map((min) => SimpleDialogOption(
          onPressed: () {
            Navigator.pop(context);
            ref.read(appSettingsProvider.notifier).setGpsInterval(min);
          },
          child: Text('$min minuts${min == current ? ' ✓' : ''}'),
        )).toList(),
      ),
    );
  }

  Future<void> _pickImageQuality(BuildContext context, WidgetRef ref, int current) async {
    final options = [60, 70, 80, 85, 90, 95];
    await showDialog(
      context: context,
      builder: (_) => SimpleDialog(
        title: const Text('Qualitat de imatge'),
        children: options.map((q) => SimpleDialogOption(
          onPressed: () {
            Navigator.pop(context);
            ref.read(appSettingsProvider.notifier).setImageQuality(q);
          },
          child: Text('$q%${q == current ? ' ✓' : ''}'),
        )).toList(),
      ),
    );
  }

  Future<void> _pickTheme(BuildContext context, WidgetRef ref, String current) async {
    final options = {'system': 'Automàtic', 'light': 'Clar', 'dark': 'Fosc'};
    await showDialog(
      context: context,
      builder: (_) => SimpleDialog(
        title: const Text('Tema'),
        children: options.entries.map((e) => SimpleDialogOption(
          onPressed: () {
            Navigator.pop(context);
            ref.read(appSettingsProvider.notifier).setThemeMode(e.key);
          },
          child: Text('${e.value}${e.key == current ? ' ✓' : ''}'),
        )).toList(),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          letterSpacing: 1.2,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
