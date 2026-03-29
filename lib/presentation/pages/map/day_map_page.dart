// lib/presentation/pages/map/day_map_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/utils/date_utils.dart';
import '../../../data/models/gps_point_model.dart';
import '../../../data/repositories/gps_repository.dart';

final _dayGpsPointsProvider = FutureProvider.family<List<GpsPointModel>, String>((ref, dayKey) {
  final repo = ref.watch(gpsRepositoryProvider);
  return repo.getPointsForDay(dayKey).then((r) => r.isSuccess ? r.value : []);
});

class DayMapPage extends ConsumerWidget {
  final String dayKey;
  const DayMapPage({super.key, required this.dayKey});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pointsAsync = ref.watch(_dayGpsPointsProvider(dayKey));
    final date = DiaryDateUtils.parseDay(dayKey);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Ruta de ${DiaryDateUtils.formatDayHeader(date)}'),
      ),
      body: pointsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (points) {
          if (points.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.location_off_outlined, size: 64, color: theme.colorScheme.onSurface.withOpacity(0.3)),
                  const SizedBox(height: 16),
                  Text(
                    'Sense punts GPS per a aquest dia',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.5),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Activa el seguiment GPS a la configuració',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.4),
                    ),
                  ),
                ],
              ),
            );
          }

          return _MapView(points: points, dayKey: dayKey);
        },
      ),
    );
  }
}

class _MapView extends StatefulWidget {
  final List<GpsPointModel> points;
  final String dayKey;
  const _MapView({required this.points, required this.dayKey});

  @override
  State<_MapView> createState() => _MapViewState();
}

class _MapViewState extends State<_MapView> {
  GpsPointModel? _selectedPoint;
  final _mapController = MapController();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final latLngs = widget.points.map((p) => LatLng(p.latitude, p.longitude)).toList();
    final center = _calculateCenter(widget.points);

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: center,
            initialZoom: 14.0,
            onTap: (_, __) => setState(() => _selectedPoint = null),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.diari_personal',
            ),
            // Polilínia de la ruta
            PolylineLayer(
              polylines: [
                Polyline(
                  points: latLngs,
                  strokeWidth: 3.0,
                  color: theme.colorScheme.primary.withOpacity(0.8),
                ),
              ],
            ),
            // Punts GPS
            MarkerLayer(
              markers: widget.points.asMap().entries.map((entry) {
                final idx = entry.key;
                final point = entry.value;
                final isFirst = idx == 0;
                final isLast = idx == widget.points.length - 1;
                final isSelected = _selectedPoint?.id == point.id;

                return Marker(
                  width: isFirst || isLast ? 36 : 24,
                  height: isFirst || isLast ? 36 : 24,
                  point: LatLng(point.latitude, point.longitude),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedPoint = point),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isFirst
                            ? Colors.green
                            : isLast
                                ? Colors.red
                                : isSelected
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.primary.withOpacity(0.7),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 4),
                        ],
                      ),
                      child: isFirst
                          ? const Icon(Icons.play_arrow, color: Colors.white, size: 18)
                          : isLast
                              ? const Icon(Icons.stop, color: Colors.white, size: 18)
                              : null,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),

        // Info del punt seleccionat
        if (_selectedPoint != null)
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      DiaryDateUtils.formatFull(_selectedPoint!.timestamp),
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_selectedPoint!.latitude.toStringAsFixed(6)}, ${_selectedPoint!.longitude.toStringAsFixed(6)}',
                      style: theme.textTheme.bodySmall,
                    ),
                    Text(
                      'Precisió: ${_selectedPoint!.accuracy.toStringAsFixed(0)}m · ${_selectedPoint!.source}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),

        // Resum superior
        Positioned(
          top: 8,
          left: 8,
          right: 8,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '${widget.points.length} punts registrats',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const Spacer(),
                  Text(
                    '${DiaryDateUtils.formatTime(widget.points.first.timestamp)} – ${DiaryDateUtils.formatTime(widget.points.last.timestamp)}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  LatLng _calculateCenter(List<GpsPointModel> points) {
    final avgLat = points.map((p) => p.latitude).reduce((a, b) => a + b) / points.length;
    final avgLng = points.map((p) => p.longitude).reduce((a, b) => a + b) / points.length;
    return LatLng(avgLat, avgLng);
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }
}
