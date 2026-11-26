import 'package:flutter/material.dart';
import '../models/workout.dart';
import '../services/db_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/metric_card.dart';
import '../widgets/route_map.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Workout> _list = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final l = await DbService.instance.getAll();
    if (mounted) setState(() => _list = l);
  }

  void _showRoute(Workout w) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(formatDate(w.dateMs)),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('${formatDuration(w.durationSec)} • ${w.steps} pasos • ${formatDistance(w.distanceM)}'),
            const SizedBox(height: 8),
            if (w.route.isEmpty)
              const Text('Sin ruta registrada.')
            else
              SizedBox(height: 300, child: RouteMap(points: w.route, follow: false)),
          ]),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final totalSteps = _list.fold<int>(0, (a, w) => a + w.steps);
    final totalDist = _list.fold<double>(0, (a, w) => a + w.distanceM);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Historial', style: t.textTheme.headlineMedium),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: MetricCard(title: 'Entrenos', value: '${_list.length}')),
          const SizedBox(width: 8),
          Expanded(child: MetricCard(title: 'Pasos', value: '$totalSteps')),
          const SizedBox(width: 8),
          Expanded(child: MetricCard(title: 'Distancia', value: formatDistance(totalDist))),
        ]),
        const SizedBox(height: 12),
        if (_list.isEmpty)
          Text('Aún no hay entrenamientos guardados.', style: TextStyle(color: t.colorScheme.secondary)),
        for (final w in _list)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: cardColorOf(context),
              borderRadius: BorderRadius.circular(12),
              child: ListTile(
                onTap: () => _showRoute(w),
                title: Text(formatDate(w.dateMs)),
                subtitle: Text('${formatDuration(w.durationSec)}  •  ${w.steps} pasos  •  ${formatDistance(w.distanceM)}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    await DbService.instance.delete(w.id!);
                    _load();
                  },
                ),
              ),
            ),
          ),
      ],
    );
  }
}
