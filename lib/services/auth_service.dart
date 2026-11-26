import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

/// Autenticacion biometrica (huella dactilar).
class AuthService {
  final LocalAuthentication _auth = LocalAuthentication();

  /// Devuelve (exito, mensaje).
  Future<(bool, String)> authenticate() async {
    try {
      final supported = await _auth.isDeviceSupported();
      if (!supported) {
        return (false, 'Este dispositivo no soporta autenticación biométrica.');
      }
      final ok = await _auth.authenticate(
        localizedReason: 'Coloca tu huella para acceder a UPFIM Fitness',
        // false = permite PIN/patron como respaldo (util en emuladores).
        options: const AuthenticationOptions(biometricOnly: false, stickyAuth: true),
      );
      return ok
          ? (true, 'Acceso concedido')
          : (false, 'Huella no reconocida. Intenta de nuevo.');
    } on PlatformException catch (e) {
      return (false, 'Error de autenticación: ${e.message ?? e.code}');
    }
  }
}
