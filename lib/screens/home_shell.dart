import 'package:flutter/material.dart';
import '../controllers/profile_controller.dart';
import '../controllers/workout_controller.dart';
import 'history_screen.dart';
import 'profile_screen.dart';
import 'workout_screen.dart';

/// Barra inferior + control del ciclo de vida para liberar sensores (RNF-01).
class HomeShell extends StatefulWidget {
  final WorkoutController workout;
  final ProfileController profile;
  final VoidCallback onLogout;
  const HomeShell({
    super.key,
    required this.workout,
    required this.profile,
    required this.onLogout,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.workout.pauseSensors();
    super.dispose();
  }

  // App a segundo plano -> libera listeners; al volver -> los reactiva.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_index == 0) widget.workout.resumeSensors();
    } else {
      widget.workout.pauseSensors();
    }
  }

  void _select(int i) {
    if (i == _index) return;
    // Al salir de la pantalla de entrenamiento se pausan sensores y GPS.
    if (_index == 0) widget.workout.pauseSensors();
    if (i == 0) widget.workout.resumeSensors();
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      WorkoutScreen(controller: widget.workout, profile: widget.profile),
      const HistoryScreen(),
      ProfileScreen(profile: widget.profile, onLogout: widget.onLogout),
    ];
    return Scaffold(
      body: SafeArea(child: pages[_index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.directions_run), label: 'Entrenar'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Historial'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}
