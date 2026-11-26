import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Perfil: nombre de usuario y correo (SharedPreferences).
class ProfileController extends ChangeNotifier {
  ProfileController._(this._prefs, this.username, this.email);
  final SharedPreferences _prefs;
  String username;
  String email;

  static Future<ProfileController> load() async {
    final p = await SharedPreferences.getInstance();
    return ProfileController._(
        p, p.getString('username') ?? 'Atleta', p.getString('email') ?? '');
  }

  Future<void> save(String u, String e) async {
    username = u.trim();
    email = e.trim();
    await _prefs.setString('username', username);
    await _prefs.setString('email', email);
    notifyListeners();
  }
}
