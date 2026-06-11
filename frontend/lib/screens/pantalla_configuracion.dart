import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/proveedores.dart';
import '../services/servicio_configuracion.dart';

class PantallaConfiguracion extends ConsumerStatefulWidget {
  const PantallaConfiguracion({super.key});

  @override
  ConsumerState<PantallaConfiguracion> createState() => _PantallaConfiguracionState();
}

class _PantallaConfiguracionState extends ConsumerState<PantallaConfiguracion> {
  final _formKey = GlobalKey<FormState>();
  final _host = TextEditingController();
  final _puerto = TextEditingController(text: '8000');
  final _apiKey = TextEditingController();

  bool _https = false;
  bool _verApi = false;
  bool _cargando = true;
  String? _estadoConexion;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final cfg = ServicioConfiguracion.instancia;
    final conexion = await cfg.leerConexion();
    final api = await cfg.obtenerApiKey();
    setState(() {
      _host.text = conexion.host;
      _puerto.text = conexion.puerto;
      _https = conexion.https;
      _apiKey.text = api ?? '';
      _cargando = false;
    });
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final cfg = ServicioConfiguracion.instancia;
    await cfg.guardarConexion(
      host: _host.text,
      puerto: _puerto.text,
      https: _https,
    );
    if (_apiKey.text.trim().isEmpty) {
      await cfg.borrarApiKey();
    } else {
      await cfg.guardarApiKey(_apiKey.text);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Configuración guardada')),
      );
    }
  }

  Future<void> _probar() async {
    if (!_formKey.currentState!.validate()) return;
    await _guardar();
    setState(() => _estadoConexion = 'Probando...');
    final ok = await ref.read(apiServiceProvider).probarConexion();
    setState(() {
      _estadoConexion = ok
          ? 'Conexión exitosa con el servidor'
          : 'No se pudo conectar. Verifica IP, puerto y que el backend esté activo.';
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const _Seccion(
              titulo: 'Servidor (Backend)',
              descripcion:
                  'Indica la dirección IP o dominio donde corre el backend. '
                  'Red local: 192.168.1.50, puerto 8000. '
                  'ngrok: pega el subdominio (ej. abc123.ngrok-free.app), '
                  'deja el puerto vacío y activa HTTPS.',
            ),
            TextFormField(
              controller: _host,
              decoration: const InputDecoration(
                labelText: 'Host / Dirección IP',
                prefixIcon: Icon(Icons.dns),
                border: OutlineInputBorder(),
                hintText: '192.168.1.50  ó  abc123.ngrok-free.app',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Ingresa el host o IP' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _puerto,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Puerto',
                prefixIcon: Icon(Icons.electrical_services),
                border: OutlineInputBorder(),
                hintText: '8000',
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return null;
                final n = int.tryParse(v.trim());
                if (n == null || n <= 0 || n > 65535) return 'Puerto inválido';
                return null;
              },
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              title: const Text('Usar HTTPS'),
              subtitle: const Text('Actívalo si tu servidor tiene certificado SSL'),
              value: _https,
              onChanged: (v) => setState(() => _https = v),
            ),
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              onPressed: _probar,
              icon: const Icon(Icons.wifi_tethering),
              label: const Text('Probar conexión'),
            ),
            if (_estadoConexion != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _estadoConexion!.startsWith('Conexión')
                      ? Colors.green.shade50
                      : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(_estadoConexion!),
              ),
            ],
            const Divider(height: 40),
            const _Seccion(
              titulo: 'API de OpenRouter',
              descripcion:
                  'Pega aquí tu clave personal de OpenRouter. Se enviará al backend '
                  'de forma segura para generar las respuestas de la IA. '
                  'Puedes obtenerla en https://openrouter.ai/keys',
            ),
            TextFormField(
              controller: _apiKey,
              obscureText: !_verApi,
              decoration: InputDecoration(
                labelText: 'Clave API (sk-or-v1-...)',
                prefixIcon: const Icon(Icons.key),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(_verApi ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _verApi = !_verApi),
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 48,
              child: FilledButton.icon(
                onPressed: _guardar,
                icon: const Icon(Icons.save),
                label: const Text('Guardar configuración'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Seccion extends StatelessWidget {
  const _Seccion({required this.titulo, required this.descripcion});
  final String titulo;
  final String descripcion;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(descripcion, style: TextStyle(color: Colors.grey.shade700)),
        ],
      ),
    );
  }
}
