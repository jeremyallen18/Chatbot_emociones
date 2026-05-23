import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/mensaje.dart';
import '../providers/proveedores.dart';
import '../widgets/burbuja_mensaje.dart';

class PantallaChat extends ConsumerStatefulWidget {
  const PantallaChat({super.key});

  @override
  ConsumerState<PantallaChat> createState() => _PantallaChatState();
}

class _PantallaChatState extends ConsumerState<PantallaChat> {
  final _controlador = TextEditingController();
  final _scroll = ScrollController();
  final List<Mensaje> _mensajes = [];
  bool _enviando = false;

  @override
  void initState() {
    super.initState();
    _cargarHistorial();
  }

  Future<void> _cargarHistorial() async {
    try {
      final lista = await ref.read(apiServiceProvider).historial();
      setState(() => _mensajes
        ..clear()
        ..addAll(lista));
    } catch (_) {}
  }

  Future<void> _enviar() async {
    final texto = _controlador.text.trim();
    if (texto.isEmpty) return;
    _controlador.clear();
    setState(() => _enviando = true);
    try {
      final m = await ref.read(apiServiceProvider).enviarMensaje(texto);
      setState(() => _mensajes.add(m));
      if (m.nivelRiesgo == 'CRITICO' || m.nivelRiesgo == 'ALTO') {
        if (mounted) _mostrarAlertaCrisis(m.nivelRiesgo);
      }
      _scroll.animateTo(
        _scroll.position.maxScrollExtent + 200,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo enviar el mensaje')),
        );
      }
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  void _mostrarAlertaCrisis(String nivel) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        icon: const Icon(Icons.favorite, color: Colors.red, size: 48),
        title: Text(nivel == 'CRITICO'
            ? 'No estás solo/a'
            : 'Recursos de apoyo'),
        content: const Text(
          'Si estás pasando por un momento difícil, hablar con alguien puede ayudar.\n\n'
          '• España: 024 (Línea de atención a la conducta suicida)\n'
          '• México: 800 290 0024 (SAPTEL)\n'
          '• Argentina: 135 (CAS)\n\n'
          'Estos servicios son gratuitos y confidenciales.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              context.push('/recursos');
            },
            child: const Text('Ver recursos'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SafeMind'),
        actions: [
          IconButton(
            icon: const Icon(Icons.medical_services_outlined),
            onPressed: () => context.push('/recursos'),
            tooltip: 'Recursos de ayuda',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/configuracion'),
            tooltip: 'Configuración',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(apiServiceProvider).cerrarSesion();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _mensajes.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Text(
                        'Hola, estoy aquí para escucharte.\n'
                        '¿Cómo te sientes hoy?',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.all(12),
                    itemCount: _mensajes.length * 2,
                    itemBuilder: (_, i) {
                      final m = _mensajes[i ~/ 2];
                      final esUsuario = i.isEven;
                      return BurbujaMensaje(
                        texto: esUsuario ? m.mensajeUsuario : m.respuestaIa,
                        esUsuario: esUsuario,
                        nivelRiesgo: esUsuario ? null : m.nivelRiesgo,
                      );
                    },
                  ),
          ),
          if (_enviando) const LinearProgressIndicator(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controlador,
                      minLines: 1,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'Escribe cómo te sientes...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  IconButton.filled(
                    icon: const Icon(Icons.send),
                    onPressed: _enviando ? null : _enviar,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
