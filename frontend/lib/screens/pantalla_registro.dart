import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/proveedores.dart';

class PantallaRegistro extends ConsumerStatefulWidget {
  const PantallaRegistro({super.key});

  @override
  ConsumerState<PantallaRegistro> createState() => _PantallaRegistroState();
}

class _PantallaRegistroState extends ConsumerState<PantallaRegistro> {
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _contrasena = TextEditingController();
  bool _cargando = false;
  String? _mensaje;

  Future<void> _registrar() async {
    setState(() {
      _cargando = true;
      _mensaje = null;
    });
    final api = ref.read(apiServiceProvider);
    try {
      await api.registrar(
        nombreUsuario: _nombre.text.trim(),
        correo: _correo.text.trim(),
        contrasena: _contrasena.text,
      );
      await api.iniciarSesion(
        correo: _correo.text.trim(),
        contrasena: _contrasena.text,
      );
      if (mounted) context.go('/chat');
    } catch (e) {
      setState(() => _mensaje = 'No se pudo registrar. Revisa los datos.');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: ListView(
          children: [
            TextField(
              controller: _nombre,
              decoration: const InputDecoration(
                labelText: 'Nombre de usuario',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _correo,
              decoration: const InputDecoration(
                labelText: 'Correo electrónico',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _contrasena,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Contraseña',
                border: OutlineInputBorder(),
              ),
            ),
            if (_mensaje != null) ...[
              const SizedBox(height: 12),
              Text(_mensaje!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _cargando ? null : _registrar,
              child: _cargando
                  ? const CircularProgressIndicator()
                  : const Text('Registrarme'),
            ),
          ],
        ),
      ),
    );
  }
}
