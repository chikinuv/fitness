import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import '../controllers/profile_controller.dart';
import '../controllers/workout_controller.dart';
import '../services/permission_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/metric_card.dart';
import '../widgets/route_map.dart';
import '../widgets/sparkline.dart';

class WorkoutScreen extends StatelessWidget {
  final WorkoutController controller;
  final ProfileController profile;
  const WorkoutScreen({super.key, required this.controller, required this.profile});

  Future<void> _start(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!await PermissionService.hasAll()) {
      if (!context.mounted) return;
      final accept = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Permisos necesarios'),
          content: const Text(
            '• Ubicación: para trazar tu ruta en el mapa y calcular distancia y velocidad.\n'
                '• Actividad física: para contar tus pasos con el podómetro.\n\n'
                'Solo se usan durante el entrenamiento.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Continuar')),
          ],
        ),
      );
      if (accept != true) return;
      final r = await PermissionService.requestAll();
      if (!r.granted) {
        messenger.showSnackBar(SnackBar(
          content: const Text('Sin permisos no se pueden activar los sensores'),
          action: r.permanent
              ? SnackBarAction(label: 'Ajustes', onPressed: openAppSettings)
              : null,
        ));
        return;
      }
    }
    if (!await Geolocator.isLocationServiceEnabled()) {
      messenger.showSnackBar(const SnackBar(content: Text('Activa el GPS del dispositivo')));
      return;
    }
    controller.startWorkout();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([controller, profile]),
      builder: (context, _) {
        final c = controller;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Hola, ${profile.username}',
                style: t.textTheme.titleMedium?.copyWith(color: t.colorScheme.secondary)),
            Text(formatDuration(c.durationSec), style: t.textTheme.displayMedium),
            for (final w in c.warnings)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('⚠ $w', style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.error)),
              ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: MetricCard(title: 'Pasos', value: '${c.steps}')),
              const SizedBox(width: 12),
              Expanded(child: MetricCard(title: 'Dist. (pasos)', value: formatDistance(c.stepDistanceM))),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: MetricCard(title: 'Dist. GPS', value: formatDistance(c.gpsDistanceM))),
              const SizedBox(width: 12),
              Expanded(child: MetricCard(title: 'Velocidad', value: '${c.speedKmh.toStringAsFixed(1)} km/h')),
            ]),
            const SizedBox(height: 12),
            MetricCard(title: 'Intensidad', value: c.intensity.label),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: cardColorOf(context), borderRadius: BorderRadius.circular(12)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Acelerómetro (m/s²)', style: t.textTheme.labelLarge),
                Text('X: ${c.ax.toStringAsFixed(2)}   Y: ${c.ay.toStringAsFixed(2)}   Z: ${c.az.toStringAsFixed(2)}'),
                Sparkline(values: c.magHistory),
                const SizedBox(height: 8),
                Text('Giroscopio (rad/s)', style: t.textTheme.labelLarge),
                Text('X: ${c.gx.toStringAsFixed(2)}   Y: ${c.gy.toStringAsFixed(2)}   Z: ${c.gz.toStringAsFixed(2)}'),
                const SizedBox(height: 8),
                Text('Orientación', style: t.textTheme.labelLarge),
                Text('Inclinación: ${c.pitch.toStringAsFixed(0)}°   Giro: ${c.roll.toStringAsFixed(0)}°'),
              ]),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 280,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: RouteMap(points: List.of(c.route), follow: true),
              ),
            ),
            const SizedBox(height: 16),
            if (!c.running)
              FilledButton(onPressed: () => _start(context), child: const Text('Iniciar entrenamiento'))
            else
              FilledButton(
                onPressed: () async {
                  final m = ScaffoldMessenger.of(context);
                  await c.stopWorkout(save: true);
                  m.showSnackBar(const SnackBar(content: Text('Entrenamiento guardado')));
                },
                child: const Text('Detener y guardar'),
              ),
          ],
        );
      },
    );
  }
}
