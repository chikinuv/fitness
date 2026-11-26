import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onSuccess;
  const LoginScreen({super.key, required this.onSuccess});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _auth = AuthService();
  String _message = 'Autentícate con tu huella para entrar';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _login());
  }

  Future<void> _login() async {
    final (ok, msg) = await _auth.authenticate();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(ok ? '✔ $msg' : msg)));
    if (ok) {
      widget.onSuccess();
    } else {
      setState(() => _message = msg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.fingerprint, size: 96),
            const SizedBox(height: 16),
            Text('UPFIM Fitness',
                textAlign: TextAlign.center, style: t.textTheme.headlineLarge),
            const SizedBox(height: 8),
            Text(_message,
                textAlign: TextAlign.center,
                style: TextStyle(color: t.colorScheme.secondary)),
            const SizedBox(height: 32),
            FilledButton(onPressed: _login, child: const Text('Desbloquear con huella')),
          ],
        ),
      ),
    );
  }
}
