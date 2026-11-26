import 'package:flutter/material.dart';
import 'controllers/profile_controller.dart';
import 'controllers/workout_controller.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final profile = await ProfileController.load();
  runApp(FitnessApp(profile: profile));
}

class FitnessApp extends StatefulWidget {
  final ProfileController profile;
  const FitnessApp({super.key, required this.profile});

  @override
  State<FitnessApp> createState() => _FitnessAppState();
}

class _FitnessAppState extends State<FitnessApp> {
  final WorkoutController _workout = WorkoutController();
  bool _authenticated = false;

  @override
  void dispose() {
    _workout.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UPFIM Fitness',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: _authenticated
          ? HomeShell(
        workout: _workout,
        profile: widget.profile,
        onLogout: () async {
          await _workout.stopWorkout(save: false);
          setState(() => _authenticated = false);
        },
      )
          : LoginScreen(onSuccess: () => setState(() => _authenticated = true)),
    );
  }
}
