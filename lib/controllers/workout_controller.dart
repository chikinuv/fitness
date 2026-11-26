import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:pedometer/pedometer.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../models/workout.dart';
import '../services/db_service.dart';

enum Intensity {
  rest('Descanso'),
  walk('Caminata'),
  jog('Trote');

  final String label;
  const Intensity(this.label);
}

/// Logica del entrenamiento: sensores + GPS + cronometro.
/// pauseSensors() cancela TODOS los streams (ahorro de bateria, RNF-01).
class WorkoutController extends ChangeNotifier {
  static const _stride = 0.75; // metros por paso (estimacion)

  bool running = false;
  bool sensorsActive = false;
  int steps = 0;
  int durationSec = 0;
  double gpsDistanceM = 0;
  double speedKmh = 0;
  Intensity intensity = Intensity.rest;
  double ax = 0, ay = 0, az = 0, gx = 0, gy = 0, gz = 0, pitch = 0, roll = 0;
  final List<double> magHistory = [];
  final List<LatLng> route = [];
  final List<String> warnings = [];

  double get stepDistanceM => steps * _stride;

  StreamSubscription<StepCount>? _stepSub;
  StreamSubscription<AccelerometerEvent>? _accSub;
  StreamSubscription<GyroscopeEvent>? _gyroSub;
  StreamSubscription<Position>? _gpsSub;
  Timer? _timer;

  int _baseline = -1;
  double _ema = 0;
  bool _stepFallback = false;
  int _lastStepMs = 0;
  Position? _last;
  int _lastNotifyMs = 0;

  void _notify({bool force = false}) {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (force || now - _lastNotifyMs >= 100) {
      _lastNotifyMs = now;
      notifyListeners();
    }
  }

  void _warn(String m) {
    if (!warnings.contains(m)) {
      warnings.add(m);
      notifyListeners();
    }
  }

  // ---------- Ciclo del entrenamiento ----------
  void startWorkout() {
    _timer?.cancel();
    steps = 0;
    durationSec = 0;
    gpsDistanceM = 0;
    speedKmh = 0;
    intensity = Intensity.rest;
    route.clear();
    magHistory.clear();
    warnings.clear();
    _baseline = -1;
    _ema = 0;
    _stepFallback = false;
    _last = null;
    running = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      durationSec++;
      _notify(force: true);
    });
    _activate();
    notifyListeners();
  }

  Future<void> stopWorkout({required bool save}) async {
    pauseSensors();
    _timer?.cancel();
    if (!running) return;
    running = false;
    if (save && durationSec > 0) {
      await DbService.instance.insert(Workout(
        dateMs: DateTime.now().millisecondsSinceEpoch - durationSec * 1000,
        durationSec: durationSec,
        steps: steps,
        distanceM: gpsDistanceM > 0 ? gpsDistanceM : stepDistanceM,
        route: List.of(route),
      ));
    }
    notifyListeners();
  }

  // ---------- Listeners (suscribir / liberar) ----------
  void _activate() {
    if (sensorsActive) return;
    sensorsActive = true;
    try {
      _stepSub = Pedometer.stepCountStream.listen(_onStep, onError: (_) {
        _stepFallback = true;
        _warn('Podómetro no disponible: se estiman pasos con el acelerómetro');
      });
    } catch (_) {
      _stepFallback = true;
      _warn('Podómetro no disponible: se estiman pasos con el acelerómetro');
    }
    try {
      _accSub = accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval)
          .listen(_onAccel, onError: (_) => _warn('Acelerómetro no disponible'));
      _gyroSub = gyroscopeEventStream(samplingPeriod: SensorInterval.uiInterval)
          .listen(_onGyro, onError: (_) => _warn('Giroscopio no disponible'));
    } catch (_) {
      _warn('Sensores de movimiento no disponibles');
    }
    try {
      _gpsSub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high, distanceFilter: 2),
      ).listen(_onPosition, onError: (_) => _warn('GPS no disponible'));
    } catch (_) {
      _warn('GPS no disponible');
    }
  }

  void pauseSensors() {
    if (!sensorsActive) return;
    _stepSub?.cancel();
    _accSub?.cancel();
    _gyroSub?.cancel();
    _gpsSub?.cancel();
    _stepSub = _accSub = _gyroSub = _gpsSub = null;
    sensorsActive = false;
    notifyListeners();
  }

  void resumeSensors() {
    if (running && !sensorsActive) _activate();
  }

  // ---------- Procesamiento ----------
  void _onStep(StepCount e) {
    if (_baseline < 0) _baseline = e.steps;
    steps = e.steps - _baseline;
    _notify();
  }

  void _onAccel(AccelerometerEvent e) {
    final mag = sqrt(e.x * e.x + e.y * e.y + e.z * e.z);
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_stepFallback && mag > 12.5 && now - _lastStepMs > 350) {
      _lastStepMs = now;
      steps++;
    }
    _ema = 0.8 * _ema + 0.2 * (mag - 9.81).abs();
    intensity = _ema < 0.7
        ? Intensity.rest
        : (_ema < 3.5 ? Intensity.walk : Intensity.jog);
    ax = e.x;
    ay = e.y;
    az = e.z;
    pitch = atan2(-e.x, sqrt(e.y * e.y + e.z * e.z)) * 180 / pi;
    roll = atan2(e.y, e.z) * 180 / pi;
    magHistory.add(mag);
    if (magHistory.length > 60) magHistory.removeAt(0);
    _notify();
  }

  void _onGyro(GyroscopeEvent e) {
    gx = e.x;
    gy = e.y;
    gz = e.z;
    _notify();
  }

  void _onPosition(Position p) {
    if (p.accuracy > 35) return; // descarta lecturas imprecisas
    var delta = 0.0;
    if (_last != null) {
      delta = Geolocator.distanceBetween(
          _last!.latitude, _last!.longitude, p.latitude, p.longitude);
      if (delta < 2) return;
    }
    _last = p;
    gpsDistanceM += delta;
    speedKmh = p.speed > 0 ? p.speed * 3.6 : speedKmh;
    route.add(LatLng(p.latitude, p.longitude));
    _notify(force: true);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _stepSub?.cancel();
    _accSub?.cancel();
    _gyroSub?.cancel();
    _gpsSub?.cancel();
    super.dispose();
  }
}
