import 'package:permission_handler/permission_handler.dart';

/// Permisos en tiempo de ejecucion: Ubicacion y Actividad fisica.
class PermissionService {
  static final _perms = [Permission.locationWhenInUse, Permission.activityRecognition];

  static Future<bool> hasAll() async {
    for (final p in _perms) {
      if (!await p.isGranted) return false;
    }
    return true;
  }

  /// granted: todo concedido. permanent: el usuario debe ir a Ajustes.
  static Future<({bool granted, bool permanent})> requestAll() async {
    final res = await _perms.request();
    return (
    granted: res.values.every((s) => s.isGranted),
    permanent: res.values.any((s) => s.isPermanentlyDenied),
    );
  }
}
