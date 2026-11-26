import 'package:flutter/material.dart';
import '../controllers/profile_controller.dart';

class ProfileScreen extends StatefulWidget {
  final ProfileController profile;
  final VoidCallback onLogout;
  const ProfileScreen({super.key, required this.profile, required this.onLogout});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _name = TextEditingController(text: widget.profile.username);
  late final TextEditingController _email = TextEditingController(text: widget.profile.email);
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    await widget.profile.save(_name.text, _email.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Perfil actualizado')));
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Perfil', style: t.textTheme.headlineMedium),
        const SizedBox(height: 16),
        Center(
          child: CircleAvatar(
            radius: 48,
            backgroundColor: t.colorScheme.primary,
            child: Text(
              _name.text.isEmpty ? '?' : _name.text[0].toUpperCase(),
              style: TextStyle(fontSize: 36, color: t.colorScheme.onPrimary),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Form(
          key: _form,
          child: Column(children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Nombre de usuario', border: OutlineInputBorder()),
              onChanged: (_) => setState(() {}),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'El nombre no puede estar vacío' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Correo electrónico', border: OutlineInputBorder()),
              validator: (v) {
                final s = v?.trim() ?? '';
                if (s.isEmpty) return null;
                return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s) ? null : 'Correo no válido';
              },
            ),
          ]),
        ),
        const SizedBox(height: 16),
        FilledButton(onPressed: _save, child: const Text('Guardar cambios')),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: widget.onLogout,
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          child: const Text('Cerrar sesión'),
        ),
      ],
    );
  }
}
