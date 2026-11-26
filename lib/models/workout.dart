import 'package:latlong2/latlong.dart';

/// Entrenamiento guardado: fecha, duracion, pasos, distancia y ruta.
class Workout {
  final int? id;
  final int dateMs;
  final int durationSec;
  final int steps;
  final double distanceM;
  final List<LatLng> route;

  const Workout({
    this.id,
    required this.dateMs,
    required this.durationSec,
    required this.steps,
    required this.distanceM,
    required this.route,
  });

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'date': dateMs,
    'duration': durationSec,
    'steps': steps,
    'distance': distanceM,
    'route': route.map((p) => '${p.latitude},${p.longitude}').join(';'),
  };

  factory Workout.fromMap(Map<String, Object?> m) {
    final raw = (m['route'] as String?) ?? '';
    final pts = <LatLng>[];
    if (raw.isNotEmpty) {
      for (final s in raw.split(';')) {
        final p = s.split(',');
        if (p.length == 2) {
          final lat = double.tryParse(p[0]);
          final lon = double.tryParse(p[1]);
          if (lat != null && lon != null) pts.add(LatLng(lat, lon));
        }
      }
    }
    return Workout(
      id: m['id'] as int?,
      dateMs: m['date'] as int,
      durationSec: m['duration'] as int,
      steps: m['steps'] as int,
      distanceM: (m['distance'] as num).toDouble(),
      route: pts,
    );
  }
}
