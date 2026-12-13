import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../model/tracking_model.dart';
import 'map_pin.dart';

extension on TrackingPoint {
  LatLng toLatLng() => LatLng(lat, lng);
}

/// OpenStreetMap with the route, the travelled part highlighted, and markers
/// for the origin, destination and the vehicle.
class TrackingMap extends StatefulWidget {
  const TrackingMap({super.key, required this.tracking});

  final TrackingModel tracking;

  @override
  State<TrackingMap> createState() => _TrackingMapState();
}

class _TrackingMapState extends State<TrackingMap> {
  final _controller = MapController();

  /// Zoom so that the whole route is visible.
  CameraFit get _fit => CameraFit.coordinates(
        coordinates: widget.tracking.allPoints.map((p) => p.toLatLng()).toList(),
        padding: const EdgeInsets.all(48),
      );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Marker _marker(TrackingPoint point, IconData icon, Color color, double size) => Marker(
        point: point.toLatLng(),
        width: size,
        height: size,
        child: MapPin(icon: icon, color: color, size: size),
      );

  @override
  Widget build(BuildContext context) {
    final t = widget.tracking;

    return Stack(
      children: [
        FlutterMap(
          mapController: _controller,
          // The camera fits the route once; later live updates only move the marker.
          options: MapOptions(initialCameraFit: _fit, minZoom: 3, maxZoom: 18),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'lk.shancodeway.parallax_orders',
            ),
            PolylineLayer(
              polylines: [
                Polyline(
                  points: t.remaining.map((p) => p.toLatLng()).toList(),
                  strokeWidth: 5,
                  color: AppColors.primaryLight,
                ),
                Polyline(
                  points: t.traveled.map((p) => p.toLatLng()).toList(),
                  strokeWidth: 5,
                  color: AppColors.primaryDark,
                ),
              ],
            ),
            MarkerLayer(
              markers: [
                _marker(t.origin.point, Icons.store, AppColors.statGreen, 32),
                _marker(t.destination.point, Icons.location_on, AppColors.statRed, 32),
                _marker(t.current, Icons.local_shipping, AppColors.primary, 44),
              ],
            ),
            const RichAttributionWidget(
              attributions: [TextSourceAttribution('OpenStreetMap contributors')],
            ),
          ],
        ),
        Positioned(
          right: AppSpacing.md,
          top: AppSpacing.md,
          child: FloatingActionButton.small(
            heroTag: null,
            backgroundColor: AppColors.white,
            onPressed: () => _controller.fitCamera(_fit),
            child: const Icon(Icons.my_location, color: AppColors.primary),
          ),
        ),
      ],
    );
  }
}