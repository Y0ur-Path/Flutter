import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../constants/sherouk.dart';
import '../theme/tariqak_colors.dart';

/// OpenStreetMap wrapper (flutter_map). No API key required.
class SheroukMap extends StatefulWidget {
  const SheroukMap({
    super.key,
    this.center,
    this.zoom = 14,
    this.markers = const [],
    this.polylines = const [],
    this.circles = const [],
    this.onTap,
    this.interactive = true,
    this.showControls = true,
    this.height = 220,
    this.borderRadius = 16,
  });

  final LatLng? center;
  final double zoom;
  final List<Marker> markers;
  final List<Polyline> polylines;
  final List<CircleMarker> circles;
  final void Function(LatLng)? onTap;
  final bool interactive;
  final bool showControls;
  final double height;
  final double borderRadius;

  /// Round pin marker helper.
  static Marker pin(LatLng p, IconData icon, Color color, {double size = 40}) => Marker(
        point: p,
        width: size,
        height: size,
        child: Icon(icon, color: color, size: size),
      );

  @override
  State<SheroukMap> createState() => _SheroukMapState();
}

class _SheroukMapState extends State<SheroukMap> {
  final MapController _controller = MapController();

  @override
  void didUpdateWidget(covariant SheroukMap old) {
    super.didUpdateWidget(old);
    final c = widget.center;
    if (c != null && c != old.center) {
      try {
        _controller.move(c, _controller.camera.zoom);
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _zoom(double d) {
    try {
      final cam = _controller.camera;
      _controller.move(cam.center, (cam.zoom + d).clamp(3, 18));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: SizedBox(
        height: widget.height,
        child: Stack(
          children: [
            FlutterMap(
              mapController: _controller,
              options: MapOptions(
                initialCenter: widget.center ?? Sherouk.center,
                initialZoom: widget.zoom,
                onTap: widget.onTap == null ? null : (_, p) => widget.onTap!(p),
                interactionOptions: InteractionOptions(
                  flags: widget.interactive ? InteractiveFlag.all & ~InteractiveFlag.rotate : InteractiveFlag.none,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.tariqak.app',
                  errorTileCallback: (tile, error, stack) {},
                  tileBuilder: (context, tileWidget, tile) => ColoredBox(
                    color: c.surfaceElevated,
                    child: tileWidget,
                  ),
                ),
                if (widget.circles.isNotEmpty) CircleLayer(circles: widget.circles),
                if (widget.polylines.isNotEmpty) PolylineLayer(polylines: widget.polylines),
                if (widget.markers.isNotEmpty) MarkerLayer(markers: widget.markers),
              ],
            ),
            if (widget.showControls && widget.interactive)
              PositionedDirectional(
                end: 8,
                bottom: 8,
                child: Column(
                  children: [
                    _MapBtn(icon: Icons.add, onTap: () => _zoom(1)),
                    const SizedBox(height: 6),
                    _MapBtn(icon: Icons.remove, onTap: () => _zoom(-1)),
                    const SizedBox(height: 6),
                    _MapBtn(
                      icon: Icons.my_location,
                      onTap: () {
                        try {
                          _controller.move(widget.center ?? Sherouk.center, widget.zoom);
                        } catch (_) {}
                      },
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MapBtn extends StatelessWidget {
  const _MapBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.cardBg,
      shape: const CircleBorder(),
      elevation: 2,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(width: 34, height: 34, child: Icon(icon, size: 18, color: c.textPrimary)),
      ),
    );
  }
}
