import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Mapa OpenStreetMap con la ruta. follow=true centra en la ultima posicion;
/// follow=false ajusta la camara para mostrar toda la ruta (historial).
class RouteMap extends StatefulWidget {
  final List<LatLng> points;
  final bool follow;
  const RouteMap({super.key, required this.points, required this.follow});

  @override
  State<RouteMap> createState() => _RouteMapState();
}

class _RouteMapState extends State<RouteMap> {
  final MapController _controller = MapController();
  bool _ready = false;

  @override
  void didUpdateWidget(covariant RouteMap old) {
    super.didUpdateWidget(old);
    if (_ready && widget.follow && widget.points.isNotEmpty) {
      _controller.move(widget.points.last, _controller.camera.zoom);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pts = widget.points;
    final fit = !widget.follow && pts.length > 1
        ? CameraFit.bounds(
      bounds: LatLngBounds.fromPoints(pts),
      padding: const EdgeInsets.all(40),
    )
        : null;
    return FlutterMap(
      mapController: _controller,
      options: MapOptions(
        initialCenter: pts.isNotEmpty ? pts.last : const LatLng(20.25, -99.09),
        initialZoom: 17,
        initialCameraFit: fit,
        onMapReady: () => _ready = true,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.fitness_app',
        ),
        PolylineLayer(polylines: [
          Polyline(points: pts, strokeWidth: 5, color: Colors.black),
        ]),
        if (pts.isNotEmpty)
          MarkerLayer(markers: [
            Marker(
              point: pts.last,
              width: 24,
              height: 24,
              child: const Icon(Icons.circle, color: Colors.black, size: 18),
            ),
          ]),
      ],
    );
  }
}
